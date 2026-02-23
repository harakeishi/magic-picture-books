import SwiftUI

struct SettingsView: View {
    @AppStorage("openai_api_key") private var apiKey = ""
    @State private var isKeyVisible = false

    var body: some View {
        NavigationStack {
            Form {
                apiKeySection
                aboutSection
            }
            .navigationTitle("設定")
        }
    }

    // MARK: - Sections

    private var apiKeySection: some View {
        Section {
            HStack {
                Group {
                    if isKeyVisible {
                        TextField("sk-...", text: $apiKey)
                    } else {
                        SecureField("sk-...", text: $apiKey)
                    }
                }
                .textContentType(.none)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

                Button {
                    isKeyVisible.toggle()
                } label: {
                    Image(systemName: isKeyVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }

            if !apiKey.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                    Text("APIキーが設定されています")
                        .foregroundStyle(.secondary)
                }
                .font(.caption)
            }
        } header: {
            Text("OpenAI API")
        } footer: {
            Text("画像生成に使用するOpenAI APIキーを入力してください。APIキーはこの端末にのみ保存されます。")
        }
    }

    private var aboutSection: some View {
        Section("このアプリについて") {
            LabeledContent("バージョン", value: "1.0.0")
            LabeledContent("画像生成モデル", value: "gpt-image-1")
            LabeledContent("対応OS", value: "iOS 17.0+")
        }
    }
}

#Preview {
    SettingsView()
}
