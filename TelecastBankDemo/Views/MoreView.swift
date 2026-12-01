import SwiftUI

struct MoreView: View {
    @EnvironmentObject private var store: BankStore
    @State private var showProfile = false
    @State private var showAbout = false
    @State private var showLogout = false
    @State private var expanded = false

    var body: some View {
        Form {
            Section("Profile") {
                Button { showProfile = true } label: {
                    HStack {
                        Image(systemName: "person.crop.circle.fill").font(.largeTitle)
                        VStack(alignment: .leading) {
                            Text(store.currentUser?.fullName ?? "Demo user").font(.headline)
                            Text(store.currentUser?.email ?? "").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("more.profileButton")
            }

            Section("Preferences") {
                Toggle("Push notifications", isOn: $store.notificationsEnabled)
                    .accessibilityIdentifier("more.notificationsToggle")
                Toggle("Face ID sign in", isOn: $store.biometricLoginEnabled)
                    .accessibilityIdentifier("more.biometricToggle")
                Picker("Appearance", selection: $store.appearance) {
                    Text("System").tag("System")
                    Text("Light").tag("Light")
                    Text("Dark").tag("Dark")
                }
                .accessibilityIdentifier("more.appearancePicker")
                Stepper("Session timeout: \(store.sessionTimeout) min", value: $store.sessionTimeout, in: 1...15)
                    .accessibilityIdentifier("more.sessionStepper")
                VStack(alignment: .leading) {
                    Text("Daily card limit: $\(Int(store.spendingLimit))")
                    Slider(value: $store.spendingLimit, in: 100...2_000, step: 50)
                        .accessibilityIdentifier("more.limitSlider")
                }
            }

            Section("Learning controls") {
                DisclosureGroup("XCUITest tips", isExpanded: $expanded) {
                    Text("Prefer accessibility identifiers over visible labels, and wait for elements to exist before interacting.")
                    Link("Apple UI testing documentation", destination: URL(string: "https://developer.apple.com/documentation/xctest/user_interface_tests")!)
                        .accessibilityIdentifier("more.documentationLink")
                }
                .accessibilityIdentifier("more.tipsDisclosure")

                Button("About this demo") { showAbout = true }
                    .accessibilityIdentifier("more.aboutButton")
            }

            Section {
                Button("Log out", role: .destructive) { showLogout = true }
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("more.logoutButton")
            }
        }
        .navigationTitle("More")
        .sheet(isPresented: $showProfile) { ProfileEditorView() }
        .alert("Telecast Bank Demo", isPresented: $showAbout) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("A local SwiftUI app built to demonstrate common XCUITest locators, gestures, waits, alerts, sheets, and forms.")
        }
        .confirmationDialog("Log out of Telecast Bank?", isPresented: $showLogout, titleVisibility: .visible) {
            Button("Log out", role: .destructive) { store.logout() }
                .accessibilityIdentifier("more.confirmLogoutButton")
            Button("Cancel", role: .cancel) { }
        }
    }
}

struct ProfileEditorView: View {
    @EnvironmentObject private var store: BankStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var contactMethod = "Email"

    var body: some View {
        NavigationStack {
            Form {
                Section("Contact information") {
                    TextField("Full name", text: $name)
                        .accessibilityIdentifier("profile.nameField")
                    TextField("Phone", text: $phone)
                        .keyboardType(.phonePad)
                        .accessibilityIdentifier("profile.phoneField")
                    Picker("Preferred contact", selection: $contactMethod) {
                        Text("Email").tag("Email")
                        Text("Phone").tag("Phone")
                        Text("Text message").tag("Text message")
                    }
                    .accessibilityIdentifier("profile.contactPicker")
                }
            }
            .navigationTitle("Edit profile")
            .onAppear {
                name = store.currentUser?.fullName ?? ""
                phone = store.currentUser?.phone ?? ""
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("profile.cancelButton")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.updateProfile(name: name, phone: phone)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                    .accessibilityIdentifier("profile.saveButton")
                }
            }
        }
    }
}
