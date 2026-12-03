import XCTest

/// Неделя 13: снимки по замечаниям участников тестирования (Айгуль, Ержан, Гульнара).
final class Week13UserIssues: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
    }

    /// Гульнара: добавила маму с астмой — совет на главной должен стать про маму.
    func testAddMomChangesAdvice() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        sleep(1); save("u1_forecast_start")
        app.tabBars.buttons["Для кого"].tap()
        app.buttons["add-person"].tap()
        let field = app.textFields["name-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.typeText("Мама\n")
        app.buttons["Давление или астма"].firstMatch.tap()
        app.buttons["save-person"].tap()
        XCTAssertTrue(app.person("Мама").waitForExistence(timeout: 5))
        app.tabBars.buttons["Прогноз"].tap()
        sleep(1); save("u1_forecast_after_mom")
    }

    /// Ержан: открыл красную пятницу — нужен совет, когда тогда гулять.
    func testRedDay() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.buttons["row-Пятница"].waitForExistence(timeout: 10))
        app.buttons["row-Пятница"].tap()
        sleep(1); save("u2_red_day")
    }

    /// Айгуль и Гульнара: после «Напомнить» — разрешение на уведомления и понятная дата.
    func testReminderConfirmation() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.buttons["row-Четверг"].waitForExistence(timeout: 10))
        app.buttons["row-Четверг"].tap()
        let remind = app.buttons["remind-button"]
        XCTAssertTrue(remind.waitForExistence(timeout: 5))
        remind.tap()
        sleep(2); save("u3_after_tap")   // если появился системный запрос — он попадёт в кадр
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["Allow", "Разрешить"] where springboard.buttons[title].exists {
            springboard.buttons[title].tap()
        }
        sleep(2); save("u3_reminder_set")
    }
}
