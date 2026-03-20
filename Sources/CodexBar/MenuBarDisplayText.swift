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
        weeklyWindow: RateWindow? = nil) -> String?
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
                showUsed: showUsed)
        }
    }

    static func sessionAndWeeklyText(
        sessionWindow: RateWindow?,
        weeklyWindow: RateWindow?,
        showUsed: Bool) -> String?
    {
        guard sessionWindow != nil || weeklyWindow != nil else { return nil }

        var parts: [String] = []

        if let session = sessionWindow {
            let percent = showUsed ? session.usedPercent : session.remainingPercent
            let clamped = min(100, max(0, percent))
            var sessionText = String(format: "S:%.0f%%", clamped)
            if let resetsAt = session.resetsAt {
                let formatter = DateFormatter()
                formatter.dateFormat = "h:mma"
                formatter.amSymbol = "a"
                formatter.pmSymbol = "p"
                sessionText += " " + formatter.string(from: resetsAt)
            }
            parts.append(sessionText)
        }

        if let weekly = weeklyWindow {
            let percent = showUsed ? weekly.usedPercent : weekly.remainingPercent
            let clamped = min(100, max(0, percent))
            parts.append(String(format: "W:%.0f%%", clamped))
        }

        return parts.joined(separator: " · ")
    }
}
