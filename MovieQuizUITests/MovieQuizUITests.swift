//
//  MovieQuizUITests.swift
//  MovieQuizUITests
//
//  Created by Дмитрий Пахомов on 26.12.2025.
//

import XCTest

final class MovieQuizUITests: XCTestCase {

    // swiftlint:disable:next implicitly_unwrapped_optional
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        try super.setUpWithError()
        continueAfterFailure = false

        app = XCUIApplication()
        app.launch()
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
        try super.tearDownWithError()
    }

    // MARK: - Poster change tests

    func testYesButtonChangesPoster() {
        let poster = app.images["Poster"]
        XCTAssertTrue(poster.waitForExistence(timeout: 5))

        let firstPoster = app.images["Poster"]
        _ = firstPoster.screenshot().pngRepresentation

        let yesButton = app.buttons["Yes"]
        XCTAssertTrue(yesButton.waitForExistence(timeout: 5))
        yesButton.tap()
        
        XCTAssertTrue(poster.waitForExistence(timeout: 5))

        let secondPoster = app.images["Poster"]
        _ = secondPoster.screenshot().pngRepresentation
        XCTAssertNotEqual(firstPoster, secondPoster,
                          "Постер не изменился после нажатия Yes")
    }

    func testNoButtonChangesPoster() {
        let poster = app.images["Poster"]
        XCTAssertTrue(poster.waitForExistence(timeout: 5))

        let firstPoster = app.images["Poster"]
        _ = firstPoster.screenshot().pngRepresentation

        let yesButton = app.buttons["No"]
        XCTAssertTrue(yesButton.waitForExistence(timeout: 5))
        yesButton.tap()
        
        XCTAssertTrue(poster.waitForExistence(timeout: 5))

        let secondPoster = app.images["Poster"]
        _ = secondPoster.screenshot().pngRepresentation
        XCTAssertNotEqual(firstPoster, secondPoster,
                          "Постер не изменился после нажатия No")
    }

    // MARK: - Alert tests

    func testAlertEndOfRound() {
        let yesButton = app.buttons["Yes"]
        XCTAssertTrue(yesButton.waitForExistence(timeout: 3))
        for _ in 1...10 {
            yesButton.tap()
        }

        let alert = app.alerts.firstMatch
        let exists = alert.waitForExistence(timeout: 10)
        XCTAssertTrue(exists, "Алерт не появился")

        XCTAssertEqual(alert.label, "Этот раунд окончен!")
        XCTAssertEqual(alert.buttons.firstMatch.label, "Сыграть ещё раз")
    }

    func testAlertDismissAndCounterReset() {
        let yesButton = app.buttons["Yes"]
        XCTAssertTrue(yesButton.waitForExistence(timeout: 3))
        for _ in 1...10 {
            yesButton.tap()
        }

        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 10))

        alert.buttons.firstMatch.tap()

        XCTAssertFalse(alert.waitForExistence(timeout: 2),
                       "Алерт не закрылся")

        let counterLabel = app.staticTexts["counterLabel"]
        XCTAssertEqual(counterLabel.label, "1/10",
                       "Счётчик не сбросился")
    }
}

