//
//  DateCalculationService.swift
//  Date Calculator
//
//  Created by Jianping on 2026/8/16.
//

import Foundation

enum DayDirection: String, CaseIterable, Identifiable {
    case after
    case before

    var id: String { rawValue }

    var title: String {
        switch self {
        case .after:
            return "After"
        case .before:
            return "Before"
        }
    }
}

struct DateCalculationService {
    private let calendar: Calendar
    private let formatter: DateFormatter

    init(
        calendar: Calendar = .autoupdatingCurrent,
        locale: Locale = Locale(identifier: "en_US"),
        timeZone: TimeZone = .autoupdatingCurrent
    ) {
        var configuredCalendar = calendar
        configuredCalendar.locale = locale
        configuredCalendar.timeZone = timeZone
        self.calendar = configuredCalendar

        let formatter = DateFormatter()
        formatter.calendar = configuredCalendar
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.dateFormat = "MMMM d, yyyy"
        self.formatter = formatter
    }

    func date(byAdjusting date: Date, days: Int, direction: DayDirection) -> Date {
        let normalizedDate = calendar.startOfDay(for: date)
        let signedOffset = direction == .after ? days : -days
        return calendar.date(byAdding: .day, value: signedOffset, to: normalizedDate) ?? normalizedDate
    }

    func daysBetween(from startDate: Date, to endDate: Date) -> Int {
        let normalizedStartDate = calendar.startOfDay(for: startDate)
        let normalizedEndDate = calendar.startOfDay(for: endDate)
        let dayCount = calendar.dateComponents([.day], from: normalizedStartDate, to: normalizedEndDate).day ?? 0
        return abs(dayCount)
    }

    func formattedDate(_ date: Date) -> String {
        formatter.string(from: calendar.startOfDay(for: date))
    }

    func daysBetweenText(from startDate: Date, to endDate: Date) -> String {
        let dayCount = daysBetween(from: startDate, to: endDate)
        return "\(dayCount) \(dayCount == 1 ? "day" : "days")"
    }

    func daysBetweenAccessibilityText(from startDate: Date, to endDate: Date) -> String {
        let formattedStartDate = formattedDate(startDate)
        let formattedEndDate = formattedDate(endDate)
        return "\(daysBetweenText(from: startDate, to: endDate)) between \(formattedStartDate) and \(formattedEndDate)"
    }

    func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }
}
