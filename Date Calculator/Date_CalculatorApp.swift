//
//  Date_CalculatorApp.swift
//  Date Calculator
//
//  Created by 建平 on 2026/8/15.
//

import SwiftUI

@main
struct Date_CalculatorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(configuration: .fromProcessInfo())
        }
    }
}

struct AppLaunchConfiguration {
    enum ScreenshotScenario: String {
        case offsetAfter = "offset_after"
        case offsetBefore = "offset_before"
        case daysBetween = "days_between"
    }

    enum VisibleSection {
        case all
        case offsetOnly
        case betweenOnly
    }

    let startDate: Date
    let dayInput: String
    let dayDirection: DayDirection
    let rangeStartDate: Date
    let rangeEndDate: Date
    let visibleSection: VisibleSection

    static func fromProcessInfo(_ processInfo: ProcessInfo = .processInfo) -> AppLaunchConfiguration {
        guard
            let rawScenario = processInfo.environment["DATECAL_SCREENSHOT_SCENARIO"],
            let scenario = ScreenshotScenario(rawValue: rawScenario)
        else {
            return .default
        }

        switch scenario {
        case .offsetAfter:
            return AppLaunchConfiguration(
                startDate: makeDate(year: 2026, month: 8, day: 16),
                dayInput: "45",
                dayDirection: .after,
                rangeStartDate: makeDate(year: 2026, month: 8, day: 16),
                rangeEndDate: makeDate(year: 2026, month: 8, day: 16),
                visibleSection: .offsetOnly
            )
        case .offsetBefore:
            return AppLaunchConfiguration(
                startDate: makeDate(year: 2026, month: 12, day: 31),
                dayInput: "120",
                dayDirection: .before,
                rangeStartDate: makeDate(year: 2026, month: 12, day: 31),
                rangeEndDate: makeDate(year: 2026, month: 12, day: 31),
                visibleSection: .offsetOnly
            )
        case .daysBetween:
            return AppLaunchConfiguration(
                startDate: makeDate(year: 2026, month: 8, day: 16),
                dayInput: "1",
                dayDirection: .after,
                rangeStartDate: makeDate(year: 2026, month: 1, day: 1),
                rangeEndDate: makeDate(year: 2026, month: 12, day: 31),
                visibleSection: .betweenOnly
            )
        }
    }

    static let `default` = AppLaunchConfiguration(
        startDate: .now,
        dayInput: "1",
        dayDirection: .after,
        rangeStartDate: .now,
        rangeEndDate: .now,
        visibleSection: .all
    )

    private static func makeDate(year: Int, month: Int, day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .autoupdatingCurrent

        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = calendar.timeZone
        components.year = year
        components.month = month
        components.day = day
        components.hour = 12

        return components.date ?? .now
    }
}
