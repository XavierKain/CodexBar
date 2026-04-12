import Foundation

/// Controls how reset dates are displayed in the menu bar for the Session + Weekly mode.
enum MenuBarResetDateStyle: String, CaseIterable, Identifiable {
    case relative
    case fixed

    var id: String { self.rawValue }

    var label: String {
        switch self {
        case .relative: "Relative"
        case .fixed: "Fixed"
        }
    }

    var description: String {
        switch self {
        case .relative: "Show relative reset time (e.g. 2d 16:00)"
        case .fixed: "Show fixed reset date (e.g. 14/04 16:00)"
        }
    }
}

/// Controls what the menu bar displays when brand icon mode is enabled.
enum MenuBarDisplayMode: String, CaseIterable, Identifiable {
    case percent
    case pace
    case both
    case sessionAndWeekly

    var id: String {
        self.rawValue
    }

    var label: String {
        switch self {
        case .percent: "Percent"
        case .pace: "Pace"
        case .both: "Both"
        case .sessionAndWeekly: "Session + Weekly"
        }
    }

    var description: String {
        switch self {
        case .percent: "Show remaining/used percentage (e.g. 45%)"
        case .pace: "Show pace indicator (e.g. +5%)"
        case .both: "Show both percentage and pace (e.g. 45% · +5%)"
        case .sessionAndWeekly: "Show session % with reset time and weekly % (e.g. S:45% 14:30 · W:72%)"
        }
    }
}
