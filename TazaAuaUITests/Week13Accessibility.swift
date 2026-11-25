import XCTest

/// Неделя 13: автоматический аудит доступности и снимки с крупным шрифтом.
final class Week13Accessibility: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()
    var log = ""

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
    }

    func audit(_ app: XCUIApplication, screen: String) {
        try? app.performAccessibilityAudit { issue in
            let el = issue.element
            let who = el.map { "\($0.elementType.rawValue)|id=\($0.identifier)|label=\($0.label)" } ?? "—"
            self.log += "\(screen)\t\(issue.auditType.rawValue)\t\(issue.compactDescription)\t\(who)\n"
            return true   // не падать: собираем все замечания в файл
        }
    }

    func walk(_ app: XCUIApplication, prefix: String, doAudit: Bool) {
        XCTAssertTrue(app.navigationBars["Прогноз"].waitForExistence(timeout: 10))
        sleep(1); save("\(prefix)_1_forecast"); if doAudit { audit(app, screen: "Прогноз") }
        var tries = 0
        while !app.buttons["row-Четверг"].isHittable && tries < 8 { app.swipeUp(); tries += 1 }
        if prefix.contains("xxxl") { save("\(prefix)_1b_forecast_scrolled") }
        app.buttons["row-Четверг"].tap(); sleep(1)
        save("\(prefix)_2_day"); if doAudit { audit(app, screen: "День") }
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tabBars.buttons["Для кого"].tap(); sleep(1)
        save("\(prefix)_3_people"); if doAudit { audit(app, screen: "Для кого") }
        app.buttons["add-person"].tap(); sleep(1)
        save("\(prefix)_4_form"); if doAudit { audit(app, screen: "Новый человек") }
        app.buttons["Отмена"].tap()
    }

    func testAuditDefaultSize() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]
        app.launch()
        walk(app, prefix: "a11y_default", doAudit: true)
        try? log.write(to: URL(fileURLWithPath: out).appendingPathComponent("audit.tsv"), atomically: true, encoding: .utf8)
    }

    func testLargestDynamicType() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData", "-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        walk(app, prefix: "a11y_xxxl", doAudit: true)
        try? log.write(to: URL(fileURLWithPath: out).appendingPathComponent("audit_xxxl.tsv"), atomically: true, encoding: .utf8)
    }
}
