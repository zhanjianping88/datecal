//
//  Date_CalculatorUITests.swift
//  Date CalculatorUITests
//
//  Created by 建平 on 2026/8/15.
//

import XCTest

final class Date_CalculatorUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testMainCalculatorsAppear() throws {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["DateCal"].exists)
        XCTAssertTrue(app.staticTexts["Days After / Before"].exists)
        XCTAssertTrue(app.staticTexts["Days Between"].exists)
    }

    @MainActor
    func testDefaultResultsAndDirectionSwitch() throws {
        let app = XCUIApplication()
        app.launch()

        let offsetResult = app.staticTexts["offsetResult"]
        let betweenResult = app.staticTexts["betweenResult"]
        let beforeButton = app.buttons["Before"]
        let dayInput = app.textFields["daysInput"]

        XCTAssertEqual(offsetResult.label, formattedDate(daysFromToday: 1))
        XCTAssertEqual(betweenResult.label, "0 days")

        beforeButton.tap()
        XCTAssertEqual(offsetResult.label, formattedDate(daysFromToday: -1))

        dayInput.tap()
        clearText(in: dayInput)
        dayInput.typeText("0")
        XCTAssertEqual(offsetResult.label, formattedDate(daysFromToday: 0))
    }

    private func formattedDate(daysFromToday offset: Int) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let resultDate = calendar.date(byAdding: .day, value: offset, to: today) ?? today

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "MMMM d, yyyy"
        return formatter.string(from: resultDate)
    }

    private func clearText(in element: XCUIElement) {
        guard let currentValue = element.value as? String else {
            return
        }

        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: currentValue.count)
        element.typeText(deleteString)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
