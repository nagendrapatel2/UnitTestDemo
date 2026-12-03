import XCTest

final class NewLoginTest: XCTestCase {

    var newLoginPage: NewLogin!

    override func setUp() {
        super.setUp()

        newLoginPage = NewLogin()
        newLoginPage.launchApplicatin()
    }

    // Test 1: Login with hardcoded data
    func testValidLogin() {

        newLoginPage.enetUsername("myemail@mail.com")
        newLoginPage.enterPassword("Welcome123")
        newLoginPage.clickLoginBtn()
    }

    // Test 2: Login with Swift test data
    func testLoginWithTestData() {

        newLoginPage.enetUsername(NewLoginTD.username)
        newLoginPage.enterPassword(NewLoginTD.password)
        newLoginPage.clickLoginBtn()
    }

    // Test 3: Login with JSON test data
    func testLoignwithJsonTestData() {

        do {

            // Load JSON test data
            let testData = try LoginTestData.load()

            // Enter username
            newLoginPage.enetUsername(testData.username)

            // Enter password
            newLoginPage.enterPassword(testData.password)

            // Click login
            newLoginPage.clickLoginBtn()

        } catch {

            XCTFail("JSON Test Data Error: \(error.localizedDescription)")
        }
    }
}
