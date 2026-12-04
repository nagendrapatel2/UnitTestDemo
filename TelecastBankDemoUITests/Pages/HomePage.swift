import XCTest

final class HomePage {

    private let app = XCUIApplication()

    // Correct locator based on actual hierarchy
    private var welcomeHeader: XCUIElement {
        app.staticTexts["Hello, Taylor"]
    }

    // Verify Home screen is displayed
    func isHomeScreenDisplayed() -> Bool {
        return welcomeHeader.waitForExistence(timeout: 10)
    }

    // Get actual welcome message
    func getWelcomeMessage() -> String {
        return welcomeHeader.label
    }
}
