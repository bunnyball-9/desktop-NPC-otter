import SwiftUI

struct SettingsView: View {
    @State private var apiKey: String = ""
    @State private var saveConfirmation: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Desktop NPC Settings")
                .font(.title2)
                .bold()

            VStack(alignment: .leading, spacing: 6) {
                Text("Claude API Key")
                    .font(.headline)
                Text("Stored securely in macOS Keychain. Get a key at console.anthropic.com")
                    .font(.caption)
                    .foregroundColor(.secondary)

                SecureField("sk-ant-...", text: $apiKey)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 340)
            }

            HStack {
                Button("Save") {
                    KeychainHelper.save(apiKey)
                    saveConfirmation = true
                }
                .buttonStyle(.borderedProminent)

                if saveConfirmation {
                    Text("Saved ✓")
                        .foregroundColor(.green)
                        .font(.caption)
                }
            }

            Divider()

            Text("Personality")
                .font(.headline)
            Text("Personality tuning is coming in a later step.")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(24)
        .frame(width: 400, height: 300)
        .onAppear {
            apiKey = KeychainHelper.load() ?? ""
        }
    }
}
