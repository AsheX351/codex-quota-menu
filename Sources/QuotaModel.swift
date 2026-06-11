import Foundation

struct QuotaData {
    let fiveHourLimit: Int
    let fiveHourUsed: Int
    let fiveHourUsedPercent: Int
    let fiveHourReset: String

    let weeklyLimit: Int
    let weeklyUsed: Int
    let weeklyUsedPercent: Int
    let weeklyReset: String

    var fiveHourRemaining: Int {
        max(0, 100 - fiveHourUsedPercent)
    }

    var weeklyRemaining: Int {
        max(0, 100 - weeklyUsedPercent)
    }

    func formatResetTime(_ isoString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        if let date = formatter.date(from: isoString) {
            let now = Date()
            let components = Calendar.current.dateComponents([.hour, .minute], from: now, to: date)
            if let hour = components.hour, let minute = components.minute {
                if hour > 0 {
                    return "\(hour)h \(minute)m"
                } else if minute > 0 {
                    return "\(minute)m"
                } else {
                    return "<1m"
                }
            }
        }
        return "--"
    }
}
