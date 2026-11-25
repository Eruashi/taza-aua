import XCTest

/// Сценарий 2: добавить человека → он появился в списке «Для кого».
final class Week11Screenshots: XCTestCase {
    let out = ProcessInfo.processInfo.environment["SHOT_DIR"] ?? NSTemporaryDirectory()

    func save(_ name: String) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        try? png.write(to: URL(fileURLWithPath: out).appendingPathComponent(name + ".png"))
    }

    func testAddPerson() {
        let app = XCUIApplication()
        app.launchArguments = ["-resetData"]   // чистые данные перед тестом
        app.launch()
        app.tabBars.buttons["Для кого"].tap()
        XCTAssertTrue(app.navigationBars["Для кого"].waitForExistence(timeout: 5))
        sleep(1); save("w11_1_list_before")

        app.buttons["add-person"].tap()
        let saveButton = app.buttons["save-person"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 5))
        XCTAssertFalse(saveButton.isEnabled, "Сохранить должна быть неактивна при пустом имени")
        sleep(1); save("w11_2_form_empty")

        // «Отмена» закрывает окно без новой записи
        app.buttons["Отмена"].tap()
        XCTAssertFalse(app.person("Даниал").exists)

        app.buttons["add-person"].tap()
        let field = app.textFields["name-field"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.typeText("Даниал\n")
        app.buttons["Ребёнок"].firstMatch.tap()
        app.buttons["district-picker"].firstMatch.tap()
        let district = app.buttons["Бостандыкский район"].firstMatch
        XCTAssertTrue(district.waitForExistence(timeout: 5))
        district.tap()
        XCTAssertTrue(saveButton.isEnabled)
        sleep(1); save("w11_3_form_filled")

        saveButton.tap()
        XCTAssertTrue(app.person("Даниал").waitForExistence(timeout: 5))
        XCTAssertTrue(app.person("Даниал").label.contains("Бостандыкский район"))
        sleep(1); save("w11_4_list_after")
    }
}

extension XCUIApplication {
    /// Строка человека: VoiceOver-метка начинается с имени.
    func person(_ name: String) -> XCUIElement {
        descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }
}
