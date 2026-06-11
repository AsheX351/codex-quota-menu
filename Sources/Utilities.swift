import Foundation

final class DateUtils {
    static func formatTimeUntilReset(_ isoString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        guard let date = formatter.date(from: isoString) else {
            return "--"
        }

        let now = Date()
        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: now, to: date)

        guard let hour = components.hour, let minute = components.minute else {
            return "--"
        }

        if hour > 0 {
            return "\(hour)h \(minute)m"
        } else if minute > 0 {
            return "\(minute)m"
        } else if let second = components.second, second > 0 {
            return "\(second)s"
        } else {
            return "<1s"
        }
    }
}
