import XCTest

/// Неделя 13: те же шаги, что у участников, после исправлений приоритета 1.
final class Week13UserFixes: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
    }

    func allowNotifications() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["Allow", "Разрешить"] where springboard.buttons[title].waitForExistence(timeout: 3) {
            springboard.buttons[title].tap(); return
        }
    }

    func add(_ app: XCUIApplication, name: String, profile: String) {
        app.tabBars.buttons["Для кого"].tap()
        app.buttons["add-person"].tap()
        let field = app.textFields["name-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.typeText("\(name)\n")
        app.buttons[profile].firstMatch.tap()
        app.buttons["save-person"].tap()
        XCTAssertTrue(app.person(name).waitForExistence(timeout: 5))
        app.tabBars.buttons["Прогноз"].tap()
    }

    /// Айгуль и Гульнара: системный запрос, затем подтверждение с датой и временем.
    func test1Reminder() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.buttons["row-Четверг"].waitForExistence(timeout: 10))
        app.buttons["row-Четверг"].tap()
        app.buttons["remind-button"].tap()
        sleep(2); save("f3_permission_alert")
        allowNotifications()
        XCTAssertTrue(app.staticTexts["Четверг, 5 ноября, в 08:00"].waitForExistence(timeout: 5)
                      || app.descendants(matching: .any)["reminder-date"].waitForExistence(timeout: 3))
        app.swipeUp()
        sleep(1); save("f3_reminder_confirmed")
    }

    /// Ержан: красная пятница для ребёнка → ближайший хороший день и напоминание на него.
    func test2RedDay() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        add(app, name: "Даниал", profile: "Ребёнок")
        app.buttons["row-Пятница"].tap()
        XCTAssertTrue(app.buttons["next-good-day"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["remind-button"].exists, "на красном дне должна быть кнопка напоминания")
        sleep(1); save("f2_red_day")
        app.buttons["remind-button"].tap(); allowNotifications()
        sleep(1); save("f2_red_day_reminder")
    }

    /// Гульнара: добавила маму → совет на главной стал для мамы; можно переключить.
    func test3Mom() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        sleep(1); save("f1_forecast_start")
        add(app, name: "Мама", profile: "Давление или астма")
        XCTAssertTrue(app.buttons["for-whom"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["for-whom"].label.contains("Мама"))
        sleep(1); save("f1_forecast_after_mom")
        app.buttons["for-whom"].tap()
        sleep(1); save("f1_for_whom_menu")
    }
}
