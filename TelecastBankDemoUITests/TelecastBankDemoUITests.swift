import XCTest

final class TelecastBankDemoUITests: XCTestCase {

    @MainActor
    func testLaunch() throws {

        let app = XCUIApplication()

        app.launch()
//        app.descendants(matching: .any).matching(identifier: "login.title")
//        let predicate = NSPredicate(format: "Label BEGINSWITH 'XXXX'")
//        let predicate = NSPredicate(format: "Label ENDSWITH '56e5'")

        XCTAssertTrue(
            app.wait(
                for: .runningForeground,
                timeout: 20
            ),
            "TelecastBankDemo failed to launch"
        )

        sleep(30)
    }
    
    
}
