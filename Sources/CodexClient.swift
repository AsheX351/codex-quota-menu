import Foundation

@MainActor
final class CodexClient {
    private let pipe = Pipe()
    private var process: Process?
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private var messageBuffer = ""
    private var nextRequestId = 1

    private struct JSONRPCRequest: Codable {
        let jsonrpc = "2.0"
        let method: String
        let params: [String: AnyCodable]
        let id: Int
    }

    private struct JSONRPCResponse: Codable {
        let jsonrpc: String
        let result: AnyCodable?
        let error: ErrorInfo?
        let id: Int

        struct ErrorInfo: Codable {
            let code: Int
            let message: String
        }
    }

    init() {
        startCodexServer()
    }

    private func startCodexServer() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/Applications/Codex.app/Contents/Resources/codex")
        process.arguments = ["app-server", "--listen", "stdio://"]
        process.standardOutput = pipe
        process.standardError = pipe

        do {
            try process.run()
            self.process = process
        } catch {
            print("Failed to start Codex app-server: \(error)")
        }
    }

    func getRateLimits() async throws -> QuotaData {
        let requestId = nextRequestId
        nextRequestId += 1

        let request = JSONRPCRequest(
            method: "account/rateLimits/read",
            params: [:],
            id: requestId
        )

        let jsonData = try encoder.encode(request)
        var jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        jsonString += "\n"

        guard let data = jsonString.data(using: .utf8) else {
            throw NSError(domain: "CodexClient", code: -1, userInfo: [NSLocalizedDescriptionKey: "Failed to encode request"])
        }

        pipe.fileHandleForWriting.write(data)

        // Read response
        let responseData = try readJSONRPCResponse()
        return try parseQuotaResponse(responseData)
    }

    private func readJSONRPCResponse() throws -> Data {
        var responseBuffer = Data()
        let fileHandle = pipe.fileHandleForReading

        // Read with timeout
        let semaphore = DispatchSemaphore(value: 0)
        var result: Data = Data()
        var error: Error?

        DispatchQueue.global().async {
            do {
                if let data = fileHandle.availableData {
                    if data.count > 0 {
                        result = data
                    }
                }
                semaphore.signal()
            } catch let e {
                error = e
                semaphore.signal()
            }
        }

        let timeout = DispatchTime.now() + .seconds(5)
        if semaphore.wait(timeout: timeout) == .timedOut {
            throw NSError(domain: "CodexClient", code: -2, userInfo: [NSLocalizedDescriptionKey: "Response timeout"])
        }

        if let error = error {
            throw error
        }

        return result
    }

    private func parseQuotaResponse(_ data: Data) throws -> QuotaData {
        let response = try decoder.decode(JSONRPCResponse.self, from: data)

        guard let result = response.result else {
            if let error = response.error {
                throw NSError(
                    domain: "CodexClient",
                    code: error.code,
                    userInfo: [NSLocalizedDescriptionKey: error.message]
                )
            }
            throw NSError(domain: "CodexClient", code: -3, userInfo: [NSLocalizedDescriptionKey: "No result in response"])
        }

        // Parse the nested result structure
        guard let dict = result.value as? [String: Any] else {
            throw NSError(domain: "CodexClient", code: -4, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
        }

        let rateLimits = try parseRateLimits(dict)
        return rateLimits
    }

    private func parseRateLimits(_ dict: [String: Any]) throws -> QuotaData {
        // Expected structure from Codex:
        // {
        //   "hourly": { "limit": N, "usage": N, "resetTime": "2026-..."},
        //   "daily": { "limit": N, "usage": N, "resetTime": "2026-..."},
        //   "weekly": { "limit": N, "usage": N, "resetTime": "2026-..."},
        //   "monthly": { "limit": N, "usage": N, "resetTime": "2026-..."},
        //   ...
        // }

        func extractQuota(_ key: String) -> (limit: Int, usage: Int, resetTime: String) {
            if let quotaDict = dict[key] as? [String: Any] {
                let limit = (quotaDict["limit"] as? NSNumber)?.intValue ?? 0
                let usage = (quotaDict["usage"] as? NSNumber)?.intValue ?? 0
                let resetTime = (quotaDict["resetTime"] as? String) ?? ""
                return (limit, usage, resetTime)
            }
            return (0, 0, "")
        }

        let fiveHour = extractQuota("fiveHourly")
        let weekly = extractQuota("weekly")

        let fiveHourPercent = fiveHour.limit > 0 ? Int(Double(fiveHour.usage) / Double(fiveHour.limit) * 100) : 0
        let weeklyPercent = weekly.limit > 0 ? Int(Double(weekly.usage) / Double(weekly.limit) * 100) : 0

        return QuotaData(
            fiveHourLimit: fiveHour.limit,
            fiveHourUsed: fiveHour.usage,
            fiveHourUsedPercent: fiveHourPercent,
            fiveHourReset: fiveHour.resetTime,
            weeklyLimit: weekly.limit,
            weeklyUsed: weekly.usage,
            weeklyUsedPercent: weeklyPercent,
            weeklyReset: weekly.resetTime
        )
    }

    deinit {
        process?.terminate()
    }
}

// Helper struct for flexible JSON decoding
struct AnyCodable: Codable {
    let value: Any

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let intVal = try? container.decode(Int.self) {
            value = intVal
        } else if let doubleVal = try? container.decode(Double.self) {
            value = doubleVal
        } else if let stringVal = try? container.decode(String.self) {
            value = stringVal
        } else if let boolVal = try? container.decode(Bool.self) {
            value = boolVal
        } else if let arrayVal = try? container.decode([AnyCodable].self) {
            value = arrayVal.map { $0.value }
        } else if let dictVal = try? container.decode([String: AnyCodable].self) {
            value = dictVal.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if value is NSNull {
            try container.encodeNil()
        } else if let intVal = value as? Int {
            try container.encode(intVal)
        } else if let doubleVal = value as? Double {
            try container.encode(doubleVal)
        } else if let stringVal = value as? String {
            try container.encode(stringVal)
        } else if let boolVal = value as? Bool {
            try container.encode(boolVal)
        }
    }
}
