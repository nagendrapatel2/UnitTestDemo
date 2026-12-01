# Telecast Bank — XCUITest Teaching Guide

## 1. Learning goals

This app lets learners practice:

- Launching and terminating an app
- Locating elements by stable accessibility identifier
- Typing into text fields and secure fields
- Tapping buttons, tab bars, toggles, segmented controls, menus, and pickers
- Scrolling forms and lists
- Handling alerts, sheets, confirmation dialogs, and the software keyboard
- Waiting for dynamic elements such as success toasts
- Searching, filtering, swiping, and long-pressing list rows
- Making assertions about navigation, labels, enabled state, and changed balances
- Resetting state by relaunching an intentionally in-memory app

## 2. Demo data

| Item | Value |
|---|---|
| Email | `learner@telecastbank.demo` |
| Password | `Banking123!` |
| Checking | Everyday Checking, starting balance $4,825.75 |
| Savings | Rainy Day Savings, starting balance $12,450.00 |
| Payees | Alex Morgan, City Power, Northside Internet |

The seeded transaction dates are computed relative to launch time. IDs, names, account numbers, amounts, and credentials are deterministic.

## 3. Add a UI test target

The requested deliverable contains the app only, so the project intentionally has no prebuilt UI-test target.

1. In Xcode choose **File → New → Target**.
2. Select **iOS UI Testing Bundle**.
3. Name it `TelecastBankDemoUITests`.
4. Set **Target to be Tested** to `TelecastBankDemo`.
5. Add test files as learners progress through the exercises.

## 4. Key accessibility identifiers

### Authentication

| Screen/control | Identifier |
|---|---|
| Email field | `login.emailField` |
| Password field | `login.passwordField` |
| Show/hide password | `login.showPasswordButton` |
| Remember toggle | `login.rememberToggle` |
| Sign in | `login.signInButton` |
| Create account | `login.createAccountButton` |
| Registration full name | `register.nameField` |
| Registration email | `register.emailField` |
| Registration phone | `register.phoneField` |
| Date of birth | `register.birthDatePicker` |
| Account type | `register.accountTypePicker` |
| Terms | `register.termsToggle` |
| Submit registration | `register.submitButton` |

### Main navigation and dashboard

| Screen/control | Identifier |
|---|---|
| Main tab view | `main.tabView` |
| Home tab | `tab.home` |
| Move money tab | `tab.money` |
| Activity tab | `tab.activity` |
| More tab | `tab.more` |
| Total balance | `dashboard.totalBalance` |
| Hide/show balance | `dashboard.balanceVisibilityButton` |
| Checking account | `dashboard.account.checking` |
| Savings account | `dashboard.account.savings` |
| Notifications | `dashboard.notificationsButton` |
| Savings progress | `dashboard.savingsProgress` |
| Savings gauge | `dashboard.savingsGauge` |

### Money operations

| Screen/control | Identifier |
|---|---|
| Operation menu | `money.operationPicker` |
| Source account | `money.sourceAccountPicker` |
| Destination account | `money.destinationAccountPicker` |
| Payee | `money.payeePicker` |
| Amount | `money.amountField` |
| Note/memo | `money.noteField` |
| Schedule date | `money.scheduleDatePicker` |
| Instant toggle | `money.instantToggle` |
| Recurring toggle | `money.recurringToggle` |
| Occurrences stepper | `money.occurrencesStepper` |
| Review | `money.reviewButton` |
| Confirm | `money.confirmButton` |
| Success toast | `money.successToast` |

### Activity and settings

| Screen/control | Identifier |
|---|---|
| Transaction list | `activity.transactionList` |
| Empty search state | `activity.emptyState` |
| Filter menu | `activity.filterMenu` |
| Profile | `more.profileButton` |
| Notifications toggle | `more.notificationsToggle` |
| Face ID toggle | `more.biometricToggle` |
| Appearance picker | `more.appearancePicker` |
| Session stepper | `more.sessionStepper` |
| Spending-limit slider | `more.limitSlider` |
| Tips disclosure | `more.tipsDisclosure` |
| About | `more.aboutButton` |
| Log out | `more.logoutButton` |
| Confirm logout | `more.confirmLogoutButton` |

Transaction rows use `transaction.<UUID>`. Prefer visible labels for seeded row exercises, or query identifiers with `BEGINSWITH 'transaction.'` when the exact transaction is not important.

## 5. Suggested lesson sequence

### Lesson A — smoke test and login

1. Launch the app.
2. Assert that the login title and email field exist.
3. Clear and enter the seeded credentials.
4. Hide the keyboard if needed.
5. Tap Sign in.
6. Assert that `dashboard.totalBalance` exists.

```swift
import XCTest

final class LoginTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    func testSeededUserCanSignIn() {
        let email = app.textFields["login.emailField"]
        XCTAssertTrue(email.waitForExistence(timeout: 2))
        email.tap()
        email.press(forDuration: 1.0)
        app.menuItems["Select All"].tap()
        email.typeText("learner@telecastbank.demo")

        let password = app.secureTextFields["login.passwordField"]
        password.tap()
        password.typeText("Banking123!")

        app.buttons["login.signInButton"].tap()
        XCTAssertTrue(app.staticTexts["dashboard.totalBalance"].waitForExistence(timeout: 3))
    }
}
```

> Depending on simulator keyboard state, `Select All` may not appear. A reusable `clearAndTypeText` helper using delete characters is a good learner exercise.

### Lesson B — negative login and alert handling

1. Enter a wrong password.
2. Tap Sign in.
3. Assert the `Sign-in failed` alert exists.
4. Tap `Try again`.
5. Assert the alert disappears.

```swift
func testWrongPasswordShowsAlert() {
    let app = XCUIApplication()
    app.launch()

    let password = app.secureTextFields["login.passwordField"]
    password.tap()
    password.press(forDuration: 1.0)
    if app.menuItems["Select All"].waitForExistence(timeout: 1) {
        app.menuItems["Select All"].tap()
    }
    password.typeText("wrong-password")
    app.buttons["login.signInButton"].tap()

    let alert = app.alerts["Sign-in failed"]
    XCTAssertTrue(alert.waitForExistence(timeout: 2))
    alert.buttons["Try again"].tap()
}
```

### Lesson C — registration form

Practice a sheet, validation, a date picker, segmented picker, toggles, secure fields, and disabled/enabled state.

Suggested assertions:

- `register.submitButton` starts disabled.
- Toggling `register.termsToggle` enables it after required fields are entered.
- Mismatched passwords display `Registration issue`.
- Valid registration dismisses the sheet and authenticates the new user.

### Lesson D — transfer and dynamic wait

1. Sign in and select **Move money**.
2. Enter `25.50` into `money.amountField`.
3. Enter a note.
4. Tap Review.
5. Confirm the confirmation dialog.
6. Wait for `money.successToast`.
7. Return Home and assert the balance text changed.

```swift
func testTransferShowsSuccessToast() {
    let app = XCUIApplication()
    app.launch()
    app.buttons["login.signInButton"].tap()
    app.tabBars.buttons["Move money"].tap()

    let amount = app.textFields["money.amountField"]
    amount.tap()
    amount.typeText("25.50")
    app.buttons["money.reviewButton"].tap()

    // The confirmation dialog button's visible title includes the amount.
    app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Confirm'")).firstMatch.tap()
    XCTAssertTrue(app.staticTexts["money.successToast"].waitForExistence(timeout: 2))
}
```

### Lesson E — search and gestures

- Open Activity and type `Power` into the search field.
- Assert that City Power is present and Payroll deposit is absent.
- Swipe the City Power row left and tap Flag.
- Long-press a transaction to open its context menu.
- Use the filter menu to show only Deposits.

### Lesson F — settings controls and logout

- Toggle notifications and Face ID.
- Change the appearance picker.
- Increment the session timeout stepper.
- Adjust the slider with `adjust(toNormalizedSliderPosition:)`.
- Expand the disclosure group.
- Open and dismiss the About alert.
- Log out through the destructive confirmation dialog.
- Assert the login screen returns.

```swift
func testSettingsAndLogout() {
    let app = XCUIApplication()
    app.launch()
    app.buttons["login.signInButton"].tap()
    app.tabBars.buttons["More"].tap()

    app.switches["more.notificationsToggle"].tap()
    app.sliders["more.limitSlider"].adjust(toNormalizedSliderPosition: 0.75)
    app.buttons["more.logoutButton"].tap()
    app.buttons["Log out"].tap()

    XCTAssertTrue(app.textFields["login.emailField"].waitForExistence(timeout: 2))
}
```

## 6. Reliable XCUITest practices to teach

1. **Use accessibility identifiers for app-owned controls.** Visible strings are acceptable for system UI such as a tab label or alert button, but are more sensitive to localization.
2. **Wait for asynchronous UI.** Use `waitForExistence(timeout:)` for sheets, alerts, toasts, and navigation results.
3. **Avoid fixed sleeps.** Expectations and predicate waits are faster and more reliable.
4. **Control state between tests.** This app resets on process relaunch because its store is in memory. Use `app.terminate()` followed by `app.launch()` when a clean state is needed.
5. **Handle the keyboard intentionally.** Query keyboard buttons or tap a safe region; do not assume the hardware-keyboard setting.
6. **Keep tests independent.** Each test should sign in or register its own user rather than depending on another test.
7. **Prefer behavior assertions.** Confirm the balance/activity changed, not merely that a button was tappable.

## 7. UI control coverage

The app provides demonstrations for:

- `Text`, `Label`, SF Symbols, and formatted values
- `TextField`, multiline `TextField`, and `SecureField`
- `Button`, bordered/prominent/destructive roles, and disabled buttons
- `Toggle`
- `Picker` in menu and segmented styles
- `DatePicker`
- `Stepper`
- `Slider`
- `ProgressView` and `Gauge`
- `Form`, `List`, and `Section`
- `NavigationStack`, toolbars, and tab bar navigation
- `Menu`
- Search field
- Alerts and confirmation dialogs
- Sheets
- Swipe actions and context menus
- `DisclosureGroup`
- `Link` and `ShareLink`
- Dynamic overlay/toast
- Empty-state content

## 8. Deliberate classroom limitations

- No backend, network calls, Keychain, persistence, encryption, real authentication, or real money movement
- USD-only formatting
- No production security or accessibility audit
- No attempt to model real banking compliance
- The app is a UI automation teaching fixture, not a production banking template
