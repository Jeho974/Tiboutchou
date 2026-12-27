import XCTest
final class Journey: XCTestCase {
    @MainActor func testLaunch() {
        let app = XCUIApplication()
        app.launchArguments = ["-Fixture","-AppleLanguages","(fr)","-AppleLocale","fr_FR"]
        app.launch()
        XCTAssertTrue(app.staticTexts["Tiboutchou"].waitForExistence(timeout: 10))
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.lifetime = .keepAlways
        add(shot)
        app.swipeUp()\n        app.buttons["save"].tap()\n        for name in ["Accueil","Agenda","Journal","Outils"] {\n            let button = app.tabBars.buttons[name]\n            XCTAssertTrue(button.waitForExistence(timeout: 5))\n            button.tap()\n            let screen = XCTAttachment(screenshot: app.screenshot())\n            screen.name = name\n            screen.lifetime = .keepAlways\n            add(screen)\n        }
    }
}
