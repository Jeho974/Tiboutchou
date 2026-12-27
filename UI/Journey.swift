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
      if name == "Accueil" {
        for key in ["weeks", "art"] {
          let link = app.buttons[key]
          if !link.isHittable { app.swipeUp() }
          XCTAssertTrue(link.waitForExistence(timeout: 5))
          link.tap()
          let title = key == "weeks" ? "Semaine par semaine" : "Rêverie"
          XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 5))
          // L’arbre accessible précède la fin de la transition de navigation.
          Thread.sleep(forTimeInterval: 0.8)
          let detail = XCTAttachment(screenshot: app.screenshot())
          detail.name = key
          detail.lifetime = .keepAlways
          add(detail)
          app.navigationBars.buttons.firstMatch.tap()
        }
      }
    }
  }
}
