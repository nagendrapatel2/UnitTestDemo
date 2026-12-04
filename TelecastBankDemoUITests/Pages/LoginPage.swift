import XCTest

final class LoginPage {
    
    //UI ELement
    let usernameField: XCUIElement
    let passwordField: XCUIElement
    let loginBtn: XCUIElement
    
    
    init(){
        usernameField = app.textFields["login.emailField"]
//        usernameField = app.textFields["login.emailField"]
        passwordField = app.secureTextFields["login.passwordField"]
        loginBtn = app.buttons["login.signInButton"]
        
    }

    private let app = XCUIApplication()

    func launchApplicatin() {
        app.launch()
    }

    func enetUsername(_ username: String) {
        usernameField.tap()
        usernameField.typeText(username)
    }

    func enterPassword(_ password: String) {

        passwordField.tap()
        passwordField.typeText(password)
    }

    func clickLoginBtn() {

        loginBtn.tap()
    }

    func getLoginMessage() -> String {

        let message = app.staticTexts["loginMessage"]

        XCTAssertTrue(
            message.waitForExistence(timeout: 5),
            "Login message not displayed"
        )

        return message.label
    }
    
    func clearUserNameTextField(){
        usernameField.doubleTap()
        let currentText = usernameField.value as? String ?? ""
        
        let deleteString = String(
            repeating: XCUIKeyboardKey.delete.rawValue,
            count: currentText.count
        )
        usernameField.typeText(deleteString)
        
    }
    
    func clearPasswordTextField(){
        passwordField.doubleTap()
        let currentText = passwordField.value as? String ?? ""
        
        let deleteString = String(
            repeating: XCUIKeyboardKey.delete.rawValue,
            count: currentText.count
        )
        passwordField.typeText(deleteString)
        
    }

    // Reusable login flow
    func login(
        username: String,
        password: String
    ) {
        clearUserNameTextField()
        enetUsername(username)
        clearPasswordTextField()
        enterPassword(password)
        clickLoginBtn()
    }
}
