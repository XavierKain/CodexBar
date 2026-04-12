import CodexBarCore
import Foundation

enum MenuBarDisplayText {
    static func percentText(window: RateWindow?, showUsed: Bool) -> String? {
        guard let window else { return nil }
        let percent = showUsed ? window.usedPercent : window.remainingPercent
        let clamped = min(100, max(0, percent))
        return String(format: "%.0f%%", clamped)
    }

    static func paceText(pace: UsagePace?) -> String? {
        guard let pace else { return nil }
        let deltaValue = Int(abs(pace.deltaPercent).rounded())
        let sign = pace.deltaPercent >= 0 ? "+" : "-"
        return "\(sign)\(deltaValue)%"
    }

    static func displayText(
        mode: MenuBarDisplayMode,
        percentWindow: RateWindow?,
        pace: UsagePace? = nil,
        showUsed: Bool,
        sessionWindow: RateWindow? = nil,
        weeklyWindow: RateWindow? = nil,
        sessionResetDateStyle: MenuBarResetDateStyle = .relative,
        weeklyResetDateStyle: MenuBarResetDateStyle = .relative) -> String?
    {
        switch mode {
        case .percent:
            return self.percentText(window: percentWindow, showUsed: showUsed)
        case .pace:
            return self.paceText(pace: pace)
        case .both:
            guard let percent = percentText(window: percentWindow, showUsed: showUsed) else { return nil }
            let paceText: String? = Self.paceText(pace: pace)
            guard let paceText else { return nil }
            return "\(percent) · \(paceText)"
        case .sessionAndWeekly:
            return self.sessionAndWeeklyText(
                sessionWindow: sessionWindow,
                weeklyWindow: weeklyWindow,
                showUsed: showUsed,
                sessionResetDateStyle: sessionResetDateStyle,
                weeklyResetDateStyle: weeklyResetDateStyle)
        }
    }

    static func sessionAndWeeklyText(
        sessionWindow: RateWindow?,
        weeklyWindow: RateWindow?,
        showUsed: Bool,
        sessionResetDateStyle: MenuBarResetDateStyle = .relative,
        weeklyResetDateStyle: MenuBarResetDateStyle = .relative) -> String?
    {
        guard sessionWindow != nil || weeklyWindow != nil else { return nil }

        var parts: [String] = []

        if let session = sessionWindow {
            let percent = showUsed ? session.usedPercent : session.remainingPercent
            let clamped = min(100, max(0, percent))
            var sessionText = String(format: "S:%.0f%%", clamped)
            if let resetsAt = session.resetsAt {
                sessionText += " " + Self.formatSessionReset(resetsAt, style: sessionResetDateStyle)
            }
            parts.append(sessionText)
        }

        if let weekly = weeklyWindow {
            let percent = showUsed ? weekly.usedPercent : weekly.remainingPercent
            let clamped = min(100, max(0, percent))
            var weeklyText = String(format: "W:%.0f%%", clamped)
            if let resetsAt = weekly.resetsAt {
                weeklyText += " " + Self.formatWeeklyReset(resetsAt, style: weeklyResetDateStyle)
            }
            parts.append(weeklyText)
        }

        return parts.joined(separator: " · ")
    }

    /// Formats a session reset for menu bar display.
    /// Sessions are short windows (e.g. 5h), so no need to show the date.
    /// - relative: remaining hours/minutes (e.g. "3h", "45m")
    /// - fixed: just the time (e.g. "21:00")
    static func formatSessionReset(_ date: Date, style: MenuBarResetDateStyle, now: Date = .init()) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: date)

        switch style {
        case .relative:
            let totalSeconds = max(0, date.timeIntervalSince(now))
            let totalMinutes = Int(totalSeconds / 60)
            let hours = totalMinutes / 60
            let minutes = totalMinutes % 60
            if hours >= 1 {
                return minutes > 0 ? "\(hours)h\(String(format: "%02d", minutes))" : "\(hours)h"
            }
            if totalMinutes >= 1 {
                return "\(totalMinutes)m"
            }
            return timeString

        case .fixed:
            return timeString
        }
    }

    /// Formats a weekly reset for menu bar display.
    /// Uses calendar day difference so Apr 12 → Apr 14 = "2d" regardless of time.
    /// - relative: "2d 16:00", "16:00" (same day)
    /// - fixed: "14/04 16:00"
    static func formatWeeklyReset(_ date: Date, style: MenuBarResetDateStyle, now: Date = .init()) -> String {
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "HH:mm"
        let timeString = timeFormatter.string(from: date)

        switch style {
        case .relative:
            let calendar = Calendar.current
            let startOfToday = calendar.startOfDay(for: now)
            let startOfTarget = calendar.startOfDay(for: date)
            let dayDiff = calendar.dateComponents([.day], from: startOfToday, to: startOfTarget).day ?? 0
            if dayDiff >= 1 {
                return "\(dayDiff)d \(timeString)"
            }
            return timeString

        case .fixed:
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd/MM HH:mm"
            return dateFormatter.string(from: date)
        }
    }
}
