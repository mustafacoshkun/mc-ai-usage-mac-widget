/* Settings window for the Anthropic session cookie and the login item. */

import ServiceManagement
import SwiftUI

struct SettingsView: View {
    let store: UsageStore

    @State private var sessionKey = ""
    @State private var organizationID = ""
    @State private var errorMessage: String?
    @State private var launchesAtLogin = SMAppService.mainApp.status == .enabled

    var body: some View {
        Form {
            Section("General") {
                Toggle("Launch at login", isOn: Binding(get: { launchesAtLogin }, set: setLaunchesAtLogin))
            }
            Section("Anthropic") {
                SecureField("Session cookie", text: $sessionKey)
                Text(store.hasSessionKey ? "A session cookie is stored in the Keychain." : "No session cookie stored.")
                    .foregroundStyle(.secondary)
                HStack {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(normalizedSessionKey.isEmpty)
                    Button("Remove", role: .destructive) {
                        Task { await remove() }
                    }
                    .disabled(!store.hasSessionKey)
                }
                TextField("Organization ID", text: $organizationID, prompt: Text("lastActiveOrg cookie, optional"))
                    .onSubmit { Task { await saveOrganizationID() } }
                HStack {
                    Text(store.organizationID.isEmpty ? "Using the Team or Enterprise organization if there is one." : "Using the chosen organization.")
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button("Apply") {
                        Task { await saveOrganizationID() }
                    }
                    .disabled(normalized(organizationID) == store.organizationID)
                }
                if let errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .onAppear {
            organizationID = store.organizationID
            NSApplication.shared.activate()
        }
    }

    private var normalizedSessionKey: String {
        normalized(sessionKey)
    }

    /// Accepts a bare cookie value or a pasted `name=value` pair.
    private func normalized(_ input: String) -> String {
        let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let separator = trimmed.firstIndex(of: "=") else { return trimmed }
        return String(trimmed[trimmed.index(after: separator)...])
    }

    private func saveOrganizationID() async {
        let value = normalized(organizationID)
        organizationID = value
        await store.setOrganizationID(value)
    }

    private func save() async {
        do {
            try await store.saveSessionKey(normalizedSessionKey)
            sessionKey = ""
            errorMessage = nil
        } catch {
            errorMessage = "Could not save to the Keychain."
        }
    }

    private func setLaunchesAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            errorMessage = nil
        } catch {
            errorMessage = "Could not change the login item."
        }
        launchesAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func remove() async {
        do {
            try await store.removeSessionKey()
            errorMessage = nil
        } catch {
            errorMessage = "Could not remove from the Keychain."
        }
    }
}
