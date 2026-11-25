import XCTest

/// Неделя 12: запись добавлена → приложение закрыто → запущено снова → запись на месте.
final class Week12Persistence: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
    }

    func testPersonSurvivesRelaunch() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]   // чистые данные перед тестом
        app.launch()
        app.tabBars.buttons["Для кого"].tap()
        app.buttons["add-person"].tap()
        let field = app.textFields["name-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.typeText("Галина Петровна\n")
        app.buttons["65 лет и старше"].firstMatch.tap()
        app.buttons["save-person"].tap()
        XCTAssertTrue(app.staticTexts["Галина Петровна"].waitForExistence(timeout: 5))
        sleep(1); save("w12_1_added")

        app.terminate()
        sleep(2); save("w12_2_app_closed")

        app.launchArguments = []   // повторный запуск БЕЗ очистки
        app.launch()
        app.tabBars.buttons["Для кого"].tap()
        XCTAssertTrue(app.staticTexts["Галина Петровна"].waitForExistence(timeout: 5))
        sleep(1); save("w12_3_after_relaunch")
    }

    func testReminderSurvivesRelaunch() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]   // чистые данные перед тестом
        app.launch()
        app.buttons["row-Четверг"].tap()
        app.buttons["remind-button"].tap()
        XCTAssertTrue(app.buttons["remind-button"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["remind-button"].label.contains("поставлено"))
        sleep(1); save("w12_4_reminder_set")
        app.terminate()
        app.launchArguments = []   // повторный запуск БЕЗ очистки
        app.launch()
        app.buttons["row-Четверг"].tap()
        XCTAssertTrue(app.buttons["remind-button"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["remind-button"].label.contains("поставлено"), "после перезапуска напоминание должно остаться")
        sleep(1); save("w12_5_reminder_after_relaunch")
    }
}
