import XCTest

/// Проходит сценарий «список → день → напомнить» и сохраняет снимки экрана.
final class ScenarioScreenshots: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot()); a.name = name; a.lifetime = .keepAlways; add(a)
    }

    func testScenario() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]   // чистые данные перед тестом
        app.launch()
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        sleep(1); save("1_list")
        app.buttons["row-Четверг"].tap()
        XCTAssertTrue(app.buttons["remind-button"].waitForExistence(timeout: 5))
        sleep(1); save("2_detail_before")
        app.buttons["remind-button"].tap()
        sleep(1); save("3_detail_after_remind")
        app.buttons["toggle-aqi"].tap()
        sleep(1); save("4_detail_aqi_shown")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        sleep(1); save("5_back_to_list")
    }
}
