//
//  Date_CalculatorTests.swift
//  Date CalculatorTests
//
//  Created by Jianping on 2026/8/15.
//

import Foundation
import Testing
@testable import Date_Calculator

struct Date_CalculatorTests {
    private let service = DateCalculationService(
        calendar: Calendar(identifier: .gregorian),
        locale: Locale(identifier: "en_US"),
        timeZone: TimeZone(secondsFromGMT: 0) ?? .gmt
    )

    @Test("Adds days across year boundary")
    func addsDaysAcrossYearBoundary() {
        let startDate = makeDate(year: 2026, month: 12, day: 30)
        let resultDate = service.date(byAdjusting: startDate, days: 5, direction: .after)

        #expect(service.formattedDate(resultDate) == "January 4, 2027")
    }

    @Test("Adds days across leap day")
    func addsDaysAcrossLeapDay() {
        let startDate = makeDate(year: 2028, month: 2, day: 28)
        let resultDate = service.date(byAdjusting: startDate, days: 1, direction: .after)

        #expect(service.formattedDate(resultDate) == "February 29, 2028")
    }

    @Test("Adds days across non leap year February")
    func addsDaysAcrossNonLeapYearFebruary() {
        let startDate = makeDate(year: 2027, month: 2, day: 28)
        let resultDate = service.date(byAdjusting: startDate, days: 1, direction: .after)

        #expect(service.formattedDate(resultDate) == "March 1, 2027")
    }

    @Test("Subtracts days correctly")
    func subtractsDaysCorrectly() {
        let startDate = makeDate(year: 2026, month: 8, day: 15)
        let resultDate = service.date(byAdjusting: startDate, days: 6, direction: .before)

        #expect(service.formattedDate(resultDate) == "August 9, 2026")
    }

    @Test("Counts absolute days between reversed dates")
    func countsAbsoluteDaysBetweenReversedDates() {
        let startDate = makeDate(year: 2026, month: 9, day: 16)
        let endDate = makeDate(year: 2026, month: 8, day: 15)

        #expect(service.daysBetween(from: startDate, to: endDate) == 32)
    }

    @Test("Formats days between with singular grammar")
    func formatsDaysBetweenWithSingularGrammar() {
        let startDate = makeDate(year: 2026, month: 8, day: 15)
        let endDate = makeDate(year: 2026, month: 8, day: 16)

        #expect(service.daysBetweenText(from: startDate, to: endDate) == "1 day")
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.calendar = Calendar(identifier: .gregorian)
        components.timeZone = TimeZone(secondsFromGMT: 0)
        components.year = year
        components.month = month
        components.day = day
        return components.date ?? .now
    }
}
