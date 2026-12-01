import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var store: BankStore
    @State private var email = "learner@telecastbank.demo"
    @State private var password = "Banking123!"
    @State private var rememberMe = true
    @State private var showPassword = false
    @State private var showRegistration = false
    @State private var showError = false
    @State private var showHelp = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 62))
                        .foregroundStyle(.blue)
                        .accessibilityIdentifier("login.bankLogo")
                    VStack(spacing: 6) {
                        Text("Telecast Bank")
                            .font(.largeTitle.bold())
                            .accessibilityIdentifier("login.title")
                        Text("A safe playground for XCUITest learners")
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    VStack(spacing: 16) {
                        TextField("Email address", text: $email)
                            .textContentType(.username)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .textFieldStyle(.roundedBorder)
                            .accessibilityIdentifier("login.emailField")

                        HStack {
                            Group {
                                if showPassword {
                                    TextField("Password", text: $password)
                                } else {
                                    SecureField("Password", text: $password)
                                }
                            }
                            .textContentType(.password)
                            .accessibilityIdentifier("login.passwordField")

                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                            }
                            .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                            .accessibilityIdentifier("login.showPasswordButton")
                        }
                        .padding(10)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))

                        Toggle("Remember me", isOn: $rememberMe)
                            .accessibilityIdentifier("login.rememberToggle")

                        Button("Sign in") {
                            showError = !store.login(email: email, password: password)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("login.signInButton")

                        HStack {
                            Button("Create account") { showRegistration = true }
                                .accessibilityIdentifier("login.createAccountButton")
                            Spacer()
                            Button("Need help?") { showHelp = true }
                                .accessibilityIdentifier("login.helpButton")
                        }
                    }
                    .padding()
                    .background(.background, in: RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.08), radius: 12, y: 4)

                    Text("Demo credentials are prefilled. All data is in memory and resets after relaunch.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("login.demoHint")
                }
                .padding()
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Welcome")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Sign-in failed", isPresented: $showError) {
                Button("Try again", role: .cancel) { }
            } message: {
                Text("Use the demo credentials or register a new in-memory user.")
            }
            .alert("Demo help", isPresented: $showHelp) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("The seeded login is learner@telecastbank.demo with password Banking123!")
            }
            .sheet(isPresented: $showRegistration) {
                RegistrationView()
            }
        }
    }
}

struct RegistrationView: View {
    @EnvironmentObject private var store: BankStore
    @Environment(\.dismiss) private var dismiss
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var dateOfBirth = Calendar.current.date(byAdding: .year, value: -25, to: Date()) ?? Date()
    @State private var accountType: AccountKind = .checking
    @State private var acceptedTerms = false
    @State private var errorMessage = ""
    @State private var showError = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Personal details") {
                    TextField("Full name", text: $fullName)
                        .textContentType(.name)
                        .accessibilityIdentifier("register.nameField")
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .accessibilityIdentifier("register.emailField")
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                        .accessibilityIdentifier("register.phoneField")
                    DatePicker("Date of birth", selection: $dateOfBirth, in: ...Date(), displayedComponents: .date)
                        .accessibilityIdentifier("register.birthDatePicker")
                }

                Section("Account preferences") {
                    Picker("Account type", selection: $accountType) {
                        ForEach(AccountKind.allCases) { kind in Text(kind.rawValue).tag(kind) }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("register.accountTypePicker")
                    Toggle("I accept the demo terms", isOn: $acceptedTerms)
                        .accessibilityIdentifier("register.termsToggle")
                }

                Section("Security") {
                    SecureField("Password", text: $password)
                        .textContentType(.newPassword)
                        .accessibilityIdentifier("register.passwordField")
                    SecureField("Confirm password", text: $confirmPassword)
                        .textContentType(.newPassword)
                        .accessibilityIdentifier("register.confirmPasswordField")
                }

                Section {
                    Button("Register") { register() }
                        .frame(maxWidth: .infinity)
                        .disabled(!acceptedTerms)
                        .accessibilityIdentifier("register.submitButton")
                }
            }
            .navigationTitle("Create account")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("register.cancelButton")
                }
            }
            .alert("Registration issue", isPresented: $showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func register() {
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            showError = true
            return
        }
        if let error = store.register(fullName: fullName, email: email, password: password, phone: phone, dateOfBirth: dateOfBirth, accountType: accountType) {
            errorMessage = error
            showError = true
        } else {
            dismiss()
        }
    }
}
