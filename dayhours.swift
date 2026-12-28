import Foundation

// The Day Hours
// Plans a 24-hour day from a list of activities and reports whether the
// plan fits, how much time is left, or by how much it overruns.
//
// Note: the original exercise added the 24 hours of the day itself to the
// activities (24 + 26 = 50). The activities below are unchanged, but they
// are now compared against the 24 hours available, which is the useful
// question: the original plan needs 26 hours, so it overruns by 2.

let hoursInDay: Double = 24

enum DayPlanError: Error, CustomStringConvertible {
    case emptyActivityName
    case invalidHours(name: String, hours: Double)
    case duplicateActivity(String)

    var description: String {
        switch self {
        case .emptyActivityName:
            return "Activity name must not be empty."
        case .invalidHours(let name, let hours):
            return "Hours for '\(name)' must be a finite number between 0 and 24 (got \(hours))."
        case .duplicateActivity(let name):
            return "Activity '\(name)' appears more than once; combine its hours into one entry."
        }
    }
}

struct Activity {
    let name: String
    let hours: Double

    init(name: String, hours: Double) throws {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw DayPlanError.emptyActivityName }
        guard hours.isFinite, hours >= 0, hours <= hoursInDay else {
            throw DayPlanError.invalidHours(name: trimmed, hours: hours)
        }
        self.name = trimmed
        self.hours = hours
    }

    /// Share of the whole day, as a percentage (8 hours -> 33.3).
    var percentOfDay: Double {
        return hours / hoursInDay * 100
    }
}

struct DayPlan {
    let activities: [Activity]

    init(activities: [Activity]) throws {
        var seen = Set<String>()
        for activity in activities {
            let key = activity.name.lowercased()
            if seen.contains(key) {
                throw DayPlanError.duplicateActivity(activity.name)
            }
            seen.insert(key)
        }
        self.activities = activities
    }

    var totalHours: Double {
        return activities.reduce(0) { $0 + $1.hours }
    }

    /// Positive when time is left over, negative when the plan overruns.
    var remainingHours: Double {
        return hoursInDay - totalHours
    }

    var fitsInDay: Bool {
        return totalHours <= hoursInDay
    }

    /// Activities sorted by hours, largest first.
    var sortedActivities: [Activity] {
        return activities.sorted { $0.hours > $1.hours }
    }

    var summary: String {
        if remainingHours > 0 {
            return "Plan uses \(formatHours(totalHours)) of 24 hours; "
                + "\(formatHours(remainingHours)) hours left unplanned."
        } else if remainingHours == 0 {
            return "Plan uses exactly 24 hours. A perfectly full day."
        } else {
            return "Plan needs \(formatHours(totalHours)) hours but a day has 24, "
                + "so it overruns by \(formatHours(-remainingHours)) hours. "
                + "Trim \(formatHours(-remainingHours)) hours to make it fit."
        }
    }
}

/// Formats hours without a trailing ".0" (8.0 -> "8", 1.5 -> "1.5").
func formatHours(_ value: Double) -> String {
    if value == value.rounded() {
        return String(Int(value))
    }
    return String(format: "%.2f", value)
}

// MARK: - Self-tests (run with: swift dayhours.swift --test)

func runTests() {
    var failures = 0
    func check(_ condition: Bool, _ label: String) {
        if condition {
            print("PASS: \(label)")
        } else {
            print("FAIL: \(label)")
            failures += 1
        }
    }

    let original = try! DayPlan(activities: [
        try! Activity(name: "Eat", hours: 1),
        try! Activity(name: "Work or study", hours: 8),
        try! Activity(name: "Other things", hours: 3),
        try! Activity(name: "Sleeping", hours: 8),
        try! Activity(name: "Time in traffic", hours: 3),
        try! Activity(name: "Time for yourself", hours: 3),
    ])
    check(original.totalHours == 26, "original activities total 26 hours")
    check(original.remainingHours == -2, "original plan overruns by 2 hours")
    check(!original.fitsInDay, "original plan does not fit in a day")

    let exact = try! DayPlan(activities: [
        try! Activity(name: "Sleep", hours: 8),
        try! Activity(name: "Work", hours: 8),
        try! Activity(name: "Free time", hours: 8),
    ])
    check(exact.fitsInDay && exact.remainingHours == 0, "24-hour plan fits exactly")

    let empty = try! DayPlan(activities: [])
    check(empty.totalHours == 0 && empty.remainingHours == 24, "empty plan leaves 24 hours")

    do {
        _ = try Activity(name: "Sleep", hours: -1)
        check(false, "negative hours are rejected")
    } catch {
        check(true, "negative hours are rejected")
    }
    do {
        _ = try DayPlan(activities: [
            try! Activity(name: "Sleep", hours: 8),
            try! Activity(name: "sleep", hours: 1),
        ])
        check(false, "duplicate activity names are rejected")
    } catch {
        check(true, "duplicate activity names are rejected")
    }

    if failures > 0 {
        print("\(failures) test(s) failed.")
        exit(1)
    }
    print("All tests passed.")
}

// MARK: - Demo

if CommandLine.arguments.contains("--test") {
    runTests()
} else {
    do {
        // Activities and hours from the original exercise.
        let plan = try DayPlan(activities: [
            try Activity(name: "Eat", hours: 1),
            try Activity(name: "Work or study", hours: 8),
            try Activity(name: "Other things", hours: 3),
            try Activity(name: "Sleeping", hours: 8),
            try Activity(name: "Time in traffic", hours: 3),
            try Activity(name: "Time for yourself", hours: 3),
        ])

        print("My day plan:")
        for activity in plan.sortedActivities {
            let percent = String(format: "%.1f", activity.percentOfDay)
            print("  \(activity.name): \(formatHours(activity.hours)) hours (\(percent)% of the day)")
        }
        print(plan.summary)
    } catch {
        print("Error: \(error)")
        exit(1)
    }
}
