import XCTest

/// Неделя 14: главный сценарий для запасного видео показа (до 1 минуты).
/// Запускается отдельно, пока simctl записывает экран.
final class Week14DemoVideo: XCTestCase {
    func pause(_ s: UInt32 = 2) { sleep(s) }

    func testDemo() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        pause(3)                                            // совет для «Я»
        app.tabBars.buttons["Для кого"].tap(); pause()
        app.buttons["add-person"].tap(); pause()
        let field = app.textFields["name-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.typeText("Мама\n"); pause(1)
        app.buttons["Давление или астма"].firstMatch.tap(); pause()
        app.buttons["save-person"].tap(); pause()
        app.tabBars.buttons["Прогноз"].tap(); pause(4)      // совет стал для мамы
        app.buttons["row-Пятница"].tap(); pause(4)          // красный день → «Когда тогда?»
        app.buttons["next-good-day"].tap(); pause(3)        // суббота
        app.buttons["remind-button"].tap(); pause(2)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for title in ["Allow", "Разрешить"] where springboard.buttons[title].waitForExistence(timeout: 3) {
            springboard.buttons[title].tap(); break
        }
        pause(2); app.swipeUp(); pause(4)                   // подтверждение: суббота, время
    }
}
