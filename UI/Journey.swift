import XCTest

final class Journey: XCTestCase {
  @MainActor func testLaunch() {
    let app = XCUIApplication()
    app.launchArguments = ["-Fixture", "-AppleLanguages", "(fr)", "-AppleLocale", "fr_FR"]
    app.launch()
    let start = app.buttons["begin"]
    XCTAssertTrue(start.waitForExistence(timeout: 10))
    let cover = XCTAttachment(screenshot: app.screenshot())
    cover.lifetime = .keepAlways
    add(cover)
    start.tap()
    XCTAssertTrue(app.navigationBars["Tiboutchou"].waitForExistence(timeout: 10))
    let shot = XCTAttachment(screenshot: app.screenshot())
    shot.lifetime = .keepAlways
    add(shot)
    app.swipeUp()
    app.buttons["save"].tap()
    for name in ["Accueil", "Agenda", "Journal", "Outils"] {
      let button = app.tabBars.buttons[name]
      XCTAssertTrue(button.waitForExistence(timeout: 5))
      button.tap()
      let screen = XCTAttachment(screenshot: app.screenshot())
      screen.name = name
      screen.lifetime = .keepAlways
      add(screen)
    }
  }
}
