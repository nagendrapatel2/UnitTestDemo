import XCTest

final class AuthenticationTests: XCTestCase {

    private var app: XCUIApplication!

    private let demoEmail = "learner@telecastbank.demo"
    private let demoPassword = "Banking123!"

    override func setUpWithError() throws {
        continueAfterFailure = false

        app = XCUIApplication()

        // Ensures each test begins with a fresh in-memory store.
        if app.state != .notRunning {
            app.terminate()
        }

        app.launch()

        XCTAssertTrue(
            app.textFields["login.emailField"]
                .waitForExistence(timeout: 10),
            "Login screen did not appear"
        )
    }

    override func tearDownWithError() throws {
        if app.state != .notRunning {
            app.terminate()
        }

        app = nil
    }

    // MARK: - Login screen tests

    @MainActor
    func testLoginScreenDisplaysExpectedControls() throws {

        XCTAssertTrue(
            app.images["login.bankLogo"].exists,
            "Bank logo is missing"
        )

        XCTAssertTrue(
            app.staticTexts["login.title"].exists,
            "Telecast Bank title is missing"
        )

        XCTAssertTrue(
            app.textFields["login.emailField"].exists,
            "Email field is missing"
        )

        XCTAssertTrue(
            passwordField().exists,
            "Password field is missing"
        )

        XCTAssertTrue(
            app.buttons["login.showPasswordButton"].exists,
            "Show-password button is missing"
        )

        XCTAssertTrue(
            app.switches["login.rememberToggle"].exists,
            "Remember-me toggle is missing"
        )

        XCTAssertTrue(
            app.buttons["login.signInButton"].exists,
            "Sign-in button is missing"
        )

        XCTAssertTrue(
            app.buttons["login.createAccountButton"].exists,
            "Create-account button is missing"
        )

        XCTAssertTrue(
            app.buttons["login.helpButton"].exists,
            "Help button is missing"
        )

        XCTAssertTrue(
            app.staticTexts["login.demoHint"].exists,
            "Demo credentials hint is missing"
        )
    }

    @MainActor
    func testSeededUserCanLoginSuccessfully() throws {

        enterLoginCredentials(
            email: demoEmail,
            password: demoPassword
        )

        app.buttons["login.signInButton"].tap()

        XCTAssertTrue(
            app.otherElements["main.tabView"]
                .waitForExistence(timeout: 10),
            "Main tab view did not appear after successful login"
        )

        XCTAssertTrue(
            app.staticTexts["dashboard.totalBalance"]
                .waitForExistence(timeout: 5),
            "Dashboard total balance did not appear"
        )

        XCTAssertFalse(
            app.textFields["login.emailField"].exists,
            "Login screen remained visible after successful login"
        )
    }

    @MainActor
    func testInvalidPasswordDisplaysSignInFailureAlert() throws {

        enterLoginCredentials(
            email: demoEmail,
            password: "Incorrect123!"
        )

        app.buttons["login.signInButton"].tap()

        let alert = app.alerts["Sign-in failed"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Sign-in failure alert did not appear"
        )

        XCTAssertTrue(
            alert.staticTexts[
                "Use the demo credentials or register a new in-memory user."
            ].exists,
            "Expected sign-in error message is missing"
        )

        alert.buttons["Try again"].tap()

        XCTAssertFalse(
            alert.waitForExistence(timeout: 2),
            "Sign-in failure alert did not close"
        )

        XCTAssertTrue(
            app.textFields["login.emailField"].exists,
            "Login screen should remain visible after failed login"
        )
    }

    @MainActor
    func testUnknownEmailDisplaysSignInFailureAlert() throws {

        enterLoginCredentials(
            email: "unknown@telecastbank.demo",
            password: demoPassword
        )

        app.buttons["login.signInButton"].tap()

        let alert = app.alerts["Sign-in failed"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Expected alert was not displayed for unknown email"
        )

        alert.buttons["Try again"].tap()
    }

    @MainActor
    func testHelpDisplaysSeededCredentials() throws {

        app.buttons["login.helpButton"].tap()

        let helpAlert = app.alerts["Demo help"]

        XCTAssertTrue(
            helpAlert.waitForExistence(timeout: 5),
            "Demo help alert did not appear"
        )

        XCTAssertTrue(
            helpAlert.staticTexts[
                "The seeded login is learner@telecastbank.demo with password Banking123!"
            ].exists,
            "Demo credentials were not shown in help alert"
        )

        helpAlert.buttons["OK"].tap()

        XCTAssertFalse(
            helpAlert.waitForExistence(timeout: 2),
            "Demo help alert did not close"
        )
    }

    @MainActor
    func testRememberMeToggleChangesValue() throws {

        let rememberToggle =
            app.switches["login.rememberToggle"]

        XCTAssertTrue(
            rememberToggle.exists,
            "Remember-me toggle is missing"
        )

        let initialValue =
            rememberToggle.value as? String

        rememberToggle.tap()

        let changedValue =
            rememberToggle.value as? String

        XCTAssertNotEqual(
            initialValue,
            changedValue,
            "Remember-me toggle value did not change"
        )
    }

    @MainActor
    func testShowPasswordChangesPasswordFieldVisibility() throws {

        let originalPasswordField =
            app.secureTextFields["login.passwordField"]

        XCTAssertTrue(
            originalPasswordField.exists,
            "Secure password field is missing"
        )

        app.buttons["login.showPasswordButton"].tap()

        let visiblePasswordField =
            app.textFields["login.passwordField"]

        XCTAssertTrue(
            visiblePasswordField.waitForExistence(timeout: 3),
            "Password did not change to a visible text field"
        )

        XCTAssertTrue(
            app.buttons["login.showPasswordButton"].exists,
            "Hide-password button is missing"
        )

        app.buttons["login.showPasswordButton"].tap()

        XCTAssertTrue(
            app.secureTextFields["login.passwordField"]
                .waitForExistence(timeout: 3),
            "Password did not return to a secure field"
        )
    }

    // MARK: - Registration screen tests

    @MainActor
    func testRegistrationScreenDisplaysAllControls() throws {

        openRegistration()

        XCTAssertTrue(
            app.textFields["register.nameField"].exists,
            "Registration name field is missing"
        )

        XCTAssertTrue(
            app.textFields["register.emailField"].exists,
            "Registration email field is missing"
        )

        XCTAssertTrue(
            app.textFields["register.phoneField"].exists,
            "Registration phone field is missing"
        )

        XCTAssertTrue(
            app.datePickers["register.birthDatePicker"].exists,
            "Birth-date picker is missing"
        )

        XCTAssertTrue(
            app.segmentedControls["register.accountTypePicker"].exists,
            "Account-type segmented picker is missing"
        )

        XCTAssertTrue(
            app.switches["register.termsToggle"].exists,
            "Terms toggle is missing"
        )

        scrollRegistrationFormDown()

        XCTAssertTrue(
            app.secureTextFields["register.passwordField"].exists,
            "Registration password field is missing"
        )

        XCTAssertTrue(
            app.secureTextFields[
                "register.confirmPasswordField"
            ].exists,
            "Confirm-password field is missing"
        )

        XCTAssertTrue(
            app.buttons["register.submitButton"].exists,
            "Register button is missing"
        )

        XCTAssertTrue(
            app.buttons["register.cancelButton"].exists,
            "Registration Cancel button is missing"
        )
    }

    @MainActor
    func testRegisterButtonIsDisabledUntilTermsAccepted() throws {

        openRegistration()

        scrollRegistrationFormDown()

        let registerButton =
            app.buttons["register.submitButton"]

        XCTAssertTrue(
            registerButton.waitForExistence(timeout: 5),
            "Register button did not appear"
        )

        XCTAssertFalse(
            registerButton.isEnabled,
            "Register button should initially be disabled"
        )

        let termsToggle =
            app.switches["register.termsToggle"]

        if !termsToggle.isHittable {
            app.swipeDown()
        }

        termsToggle.tap()

        if !registerButton.isHittable {
            app.swipeUp()
        }

        XCTAssertTrue(
            registerButton.isEnabled,
            "Register button should be enabled after accepting terms"
        )
    }

    @MainActor
    func testCancelRegistrationReturnsToLogin() throws {

        openRegistration()

        app.buttons["register.cancelButton"].tap()

        XCTAssertTrue(
            app.textFields["login.emailField"]
                .waitForExistence(timeout: 5),
            "Login screen did not return after cancelling registration"
        )

        XCTAssertFalse(
            app.textFields["register.nameField"].exists,
            "Registration sheet remained visible after cancellation"
        )
    }

    @MainActor
    func testMismatchedPasswordsDisplayRegistrationAlert() throws {

        openRegistration()

        enterRegistrationDetails(
            name: "Jordan Learner",
            email: "jordan\(uniqueSuffix())@example.com",
            phone: "5550103030",
            password: "Testing123!",
            confirmPassword: "Different123!"
        )

        acceptTermsIfNeeded()

        let registerButton =
            app.buttons["register.submitButton"]

        XCTAssertTrue(
            registerButton.waitForExistence(timeout: 5),
            "Register button did not appear"
        )

        registerButton.tap()

        let alert =
            app.alerts["Registration issue"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Registration issue alert did not appear"
        )

        XCTAssertTrue(
            alert.staticTexts["Passwords do not match."].exists,
            "Password mismatch message was not displayed"
        )

        alert.buttons["OK"].tap()

        XCTAssertFalse(
            alert.waitForExistence(timeout: 2),
            "Registration alert did not close"
        )
    }

    @MainActor
    func testShortPasswordDisplaysValidationAlert() throws {

        openRegistration()

        enterRegistrationDetails(
            name: "Sam Learner",
            email: "sam\(uniqueSuffix())@example.com",
            phone: "5550104040",
            password: "12345",
            confirmPassword: "12345"
        )

        acceptTermsIfNeeded()

        app.buttons["register.submitButton"].tap()

        let alert =
            app.alerts["Registration issue"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Registration issue alert did not appear"
        )

        XCTAssertTrue(
            alert.staticTexts[
                "Password must contain at least 8 characters."
            ].exists,
            "Short-password validation message is missing"
        )

        alert.buttons["OK"].tap()
    }

    @MainActor
    func testInvalidEmailDisplaysValidationAlert() throws {

        openRegistration()

        enterRegistrationDetails(
            name: "Alex Learner",
            email: "invalid-email",
            phone: "5550105050",
            password: "Testing123!",
            confirmPassword: "Testing123!"
        )

        acceptTermsIfNeeded()

        app.buttons["register.submitButton"].tap()

        let alert =
            app.alerts["Registration issue"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Registration issue alert did not appear"
        )

        XCTAssertTrue(
            alert.staticTexts[
                "Enter a valid email address."
            ].exists,
            "Invalid-email message is missing"
        )

        alert.buttons["OK"].tap()
    }

    @MainActor
    func testDuplicateEmailDisplaysValidationAlert() throws {

        openRegistration()

        enterRegistrationDetails(
            name: "Existing Learner",
            email: demoEmail,
            phone: "5550106060",
            password: "Testing123!",
            confirmPassword: "Testing123!"
        )

        acceptTermsIfNeeded()

        app.buttons["register.submitButton"].tap()

        let alert =
            app.alerts["Registration issue"]

        XCTAssertTrue(
            alert.waitForExistence(timeout: 5),
            "Registration issue alert did not appear"
        )

        XCTAssertTrue(
            alert.staticTexts[
                "An account with this email already exists."
            ].exists,
            "Duplicate-email validation message is missing"
        )

        alert.buttons["OK"].tap()
    }

    @MainActor
    func testUserCanSelectSavingsAccountType() throws {

        openRegistration()

        let accountTypePicker =
            app.segmentedControls[
                "register.accountTypePicker"
            ]

        XCTAssertTrue(
            accountTypePicker.waitForExistence(timeout: 5),
            "Account-type picker did not appear"
        )

        accountTypePicker.buttons["Savings"].tap()

        XCTAssertEqual(
            accountTypePicker.buttons["Savings"].value as? String,
            "1",
            "Savings account type was not selected"
        )
    }

    @MainActor
    func testValidUserRegistrationAuthenticatesUser() throws {

        let uniqueEmail =
            "newlearner\(uniqueSuffix())@example.com"

        openRegistration()

        enterRegistrationDetails(
            name: "New Learner",
            email: uniqueEmail,
            phone: "5550107070",
            password: "Testing123!",
            confirmPassword: "Testing123!"
        )

        let accountTypePicker =
            app.segmentedControls[
                "register.accountTypePicker"
            ]

        accountTypePicker.buttons["Savings"].tap()

        acceptTermsIfNeeded()

        let registerButton =
            app.buttons["register.submitButton"]

        XCTAssertTrue(
            registerButton.isEnabled,
            "Register button should be enabled"
        )

        registerButton.tap()

        // Successful registration automatically authenticates the user.
        XCTAssertTrue(
            app.otherElements["main.tabView"]
                .waitForExistence(timeout: 10),
            "Main tab view did not appear after registration"
        )

        XCTAssertTrue(
            app.staticTexts["dashboard.totalBalance"]
                .waitForExistence(timeout: 5),
            "Dashboard did not appear after registration"
        )

        XCTAssertTrue(
            app.navigationBars["Hello, New"].exists,
            "Expected registered-user greeting is missing"
        )
    }

    // MARK: - Helper methods

    @MainActor
    private func openRegistration() {

        let createAccountButton =
            app.buttons["login.createAccountButton"]

        XCTAssertTrue(
            createAccountButton.waitForExistence(timeout: 5),
            "Create-account button did not appear"
        )

        createAccountButton.tap()

        XCTAssertTrue(
            app.navigationBars["Create account"]
                .waitForExistence(timeout: 5),
            "Registration sheet did not appear"
        )
    }

    @MainActor
    private func enterLoginCredentials(
        email: String,
        password: String
    ) {

        let emailField =
            app.textFields["login.emailField"]

        replaceText(
            in: emailField,
            with: email
        )

        let passwordElement =
            passwordField()

        replaceText(
            in: passwordElement,
            with: password
        )

        dismissKeyboardIfPresent()
    }

    @MainActor
    private func enterRegistrationDetails(
        name: String,
        email: String,
        phone: String,
        password: String,
        confirmPassword: String
    ) {

        replaceText(
            in: app.textFields["register.nameField"],
            with: name
        )

        replaceText(
            in: app.textFields["register.emailField"],
            with: email
        )

        replaceText(
            in: app.textFields["register.phoneField"],
            with: phone
        )

        dismissKeyboardIfPresent()

        scrollRegistrationFormDown()

        replaceText(
            in: app.secureTextFields[
                "register.passwordField"
            ],
            with: password
        )

        replaceText(
            in: app.secureTextFields[
                "register.confirmPasswordField"
            ],
            with: confirmPassword
        )

        dismissKeyboardIfPresent()
    }

    @MainActor
    private func acceptTermsIfNeeded() {

        let termsToggle =
            app.switches["register.termsToggle"]

        if !termsToggle.isHittable {
            app.swipeDown()
        }

        XCTAssertTrue(
            termsToggle.waitForExistence(timeout: 5),
            "Terms toggle did not appear"
        )

        let currentValue =
            termsToggle.value as? String

        if currentValue != "1" {
            termsToggle.tap()
        }

        if !app.buttons["register.submitButton"].isHittable {
            app.swipeUp()
        }
    }

    @MainActor
    private func scrollRegistrationFormDown() {

        let password =
            app.secureTextFields["register.passwordField"]

        if !password.isHittable {
            app.swipeUp()
        }

        XCTAssertTrue(
            password.waitForExistence(timeout: 5),
            "Registration password field did not appear"
        )
    }

    @MainActor
    private func passwordField() -> XCUIElement {

        let secureField =
            app.secureTextFields["login.passwordField"]

        if secureField.exists {
            return secureField
        }

        return app.textFields["login.passwordField"]
    }

    @MainActor
    private func replaceText(
        in element: XCUIElement,
        with newText: String
    ) {

        XCTAssertTrue(
            element.waitForExistence(timeout: 5),
            "Expected input field did not exist"
        )

        element.tap()

        if let existingText = element.value as? String,
           !existingText.isEmpty,
           existingText != element.placeholderValue {

            let deleteCharacters =
                String(
                    repeating: XCUIKeyboardKey.delete.rawValue,
                    count: existingText.count
                )

            element.typeText(deleteCharacters)
        }

        element.typeText(newText)
    }

    @MainActor
    private func dismissKeyboardIfPresent() {

        guard app.keyboards.count > 0 else {
            return
        }

        let doneButton =
            app.keyboards.buttons["Done"]

        if doneButton.exists {
            doneButton.tap()
            return
        }

        let returnButton =
            app.keyboards.buttons["Return"]

        if returnButton.exists {
            returnButton.tap()
            return
        }

        // Swiping down is usually reliable for a Form or ScrollView.
        app.swipeDown()
    }

    private func uniqueSuffix() -> String {
        String(Int(Date().timeIntervalSince1970))
    }
}
