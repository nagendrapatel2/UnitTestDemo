# Telecast Bank Demo

A deliberately test-friendly SwiftUI banking playground for teaching XCUITest on **iOS 18+** and **iPhone 16-family simulators or newer**.

## Included

- Seeded login, registration, login validation, and logout
- Two seeded accounts with deterministic names and starting balances
- Deposit, withdrawal, account transfer, and bill-payment flows
- Searchable/filterable transaction activity
- Profile editing and preference controls
- Stable accessibility identifiers for automation
- Alerts, confirmation dialogs, sheets, menus, swipe actions, context menus, forms, navigation, tabs, keyboard input, progress, gauge, picker, date picker, slider, stepper, toggles, link, and share sheet entry point

## Requirements

- macOS with Xcode 16 or later
- iOS 18 simulator runtime
- Recommended simulator: iPhone 16 or newer

## Run

1. Unzip the package.
2. Open `TelecastBankDemo.xcodeproj` in Xcode.
3. Select the `TelecastBankDemo` scheme.
4. Select an iPhone 16-family simulator running iOS 18 or later.
5. Press **Run** (`⌘R`).

## Seeded credentials

- Email: `learner@telecastbank.demo`
- Password: `Banking123!`

All state is intentionally in memory. Stop and relaunch the app to restore the seeded state.

See `TEACHING_GUIDE.md` for the control map, lesson plan, and example XCUITest code.
