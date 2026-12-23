// ios/PetHomepage/Features/Settings/SettingsView.swift
import SwiftUI

struct SettingsView: View {
    @State private var model: SettingsViewModel
    @State private var syncError: String?
    @State private var showPair = false
    @State private var petName = ""
    @State private var petSpecies = "dog"

    private let petStore: PetStore

    // "Scan a record" → /api/extract config (read by ContentView when building the service).
    @AppStorage("extractEndpoint") private var extractEndpoint = ""
    @AppStorage("extractSecret") private var extractSecret = ""

    init(model: SettingsViewModel, petStore: PetStore) {
        _model = State(initialValue: model)
        self.petStore = petStore
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                NotebookPageHeader(title: "Settings", subtitle: "Preferences")
                    .padding(.top, 12) // clear the drag handle
                ScrollView {
                    VStack(spacing: 18) {
                        NotebookCard {
                            VStack(spacing: 0) {
                                FieldRow(label: "Name") {
                                    TextField("e.g. Sandy", text: $petName)
                                        .multilineTextAlignment(.trailing)
                                        .foregroundStyle(Notebook.text)
                                        .onChange(of: petName) { _, new in
                                            let trimmed = new.trimmingCharacters(in: .whitespaces)
                                            if !trimmed.isEmpty { try? petStore.setName(trimmed) }
                                        }
                                }
                                Divider().overlay(Notebook.hairline)
                                FieldRow(label: "Species") {
                                    Picker("", selection: $petSpecies) {
                                        Text("🐶  Dog").tag("dog")
                                        Text("🐱  Cat").tag("cat")
                                        Text("🐾  Other").tag("other")
                                    }
                                    .labelsHidden().tint(Notebook.accentInk)
                                    .onChange(of: petSpecies) { _, new in try? petStore.setSpecies(new) }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                        .onAppear {
                            if let pet = try? petStore.currentPet() {
                                petName = pet.name
                                petSpecies = pet.species
                            }
                        }

                        NotebookCard {
                            VStack(alignment: .leading, spacing: 14) {
                                NotebookSectionLabel("Desktop mirror")
                                Toggle("Mirror to dashboard", isOn: $model.isMirroringEnabled)
                                    .font(.dm(16, .medium))
                                    .tint(Notebook.accent)
                                Text(model.privacyNote)
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)

                                Button {
                                    showPair = true
                                } label: {
                                    Label("Pair a device", systemImage: "qrcode.viewfinder")
                                        .frame(maxWidth: .infinity)
                                }
                                .buttonStyle(NotebookPillStyle(expands: true))
                                Text("Scan the QR on your dashboard, or type the short code — no copy-paste.")
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)

                                DisclosureGroup("Set up manually") {
                                  VStack(alignment: .leading, spacing: 14) {
                                field {
                                    TextField("Deployment URL", text: $model.mirrorEndpoint,
                                              prompt: Text("https://…convex.site/mirror/push"))
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .keyboardType(.URL)
                                }
                                field {
                                    SecureField("Mirror token", text: $model.mirrorToken,
                                                prompt: Text("Paste token from dashboard"))
                                }
                                Text("Mint a token on the web dashboard, then paste it here with your deployment URL. The token is stored in the device Keychain.")
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)
                                  }
                                }
                                .tint(Notebook.accentInk)

                                Button("Sync now") {
                                    Task {
                                        do { _ = try await model.syncNow() }
                                        catch { syncError = error.localizedDescription }
                                    }
                                }
                                .buttonStyle(NotebookPillStyle(expands: true))
                                .disabled(!model.isMirroringEnabled)

                                if let syncError {
                                    Text(syncError).font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.danger)
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                        .sheet(isPresented: $showPair) {
                            PairDeviceView(service: URLSessionPairingService()) { token, endpoint in
                                model.applyPairing(token: token, endpoint: endpoint)
                            }
                        }

                        NotebookCard {
                            VStack(alignment: .leading, spacing: 14) {
                                NotebookSectionLabel("Walk detection")
                                NavigationLink {
                                    WalkDetectionSettingsView()
                                } label: {
                                    HStack {
                                        Label("Auto-detect walks", systemImage: "figure.walk.motion")
                                            .font(.dm(16, .medium))
                                            .foregroundStyle(Notebook.text)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.dm(12, .bold, relativeTo: .caption))
                                            .foregroundStyle(Notebook.muted)
                                    }
                                }
                                Text("Get a prompt when a walk starts and log it automatically when you're back home.")
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)
                            }
                        }
                        .padding(.horizontal, 18)

                        NotebookCard {
                            VStack(alignment: .leading, spacing: 14) {
                                NotebookSectionLabel("Ideas")
                                NavigationLink {
                                    IdeaListView(store: FileIdeaStore.documents(), screen: nil)
                                } label: {
                                    HStack {
                                        Label("Idea scratchpad", systemImage: "lightbulb")
                                            .font(.dm(16, .medium))
                                            .foregroundStyle(Notebook.text)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.dm(12, .bold, relativeTo: .caption))
                                            .foregroundStyle(Notebook.muted)
                                    }
                                }
                                .accessibilityIdentifier("settings.ideas")
                                Text("Jot down improvements as you use the app — or just shake the phone from any screen.")
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)
                            }
                        }
                        .padding(.horizontal, 18)

                        NotebookCard {
                            VStack(alignment: .leading, spacing: 14) {
                                NotebookSectionLabel("AI record extraction")
                                field {
                                    TextField("Endpoint URL", text: $extractEndpoint,
                                              prompt: Text("https://…/api/extract"))
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .keyboardType(.URL)
                                }
                                field {
                                    SecureField("Extract secret", text: $extractSecret,
                                                prompt: Text("x-extract-secret"))
                                }
                                Text("Powers “Scan a record.” Point this at your deployed /api/extract and paste its EXTRACT_SECRET.")
                                    .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)
                            }
                        }
                        .padding(.horizontal, 18)

                        NotebookCard {
                            VStack(alignment: .leading, spacing: 12) {
                                NotebookSectionLabel("Documents · iCloud Drive")
                                if model.documentRows.isEmpty {
                                    Text("No documents yet. Uploaded records appear here.")
                                        .font(.dm(16)).foregroundStyle(Notebook.muted)
                                } else {
                                    ForEach(model.documentRows) { row in
                                        documentRow(row)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 18)
                    }
                    .padding(.top, Notebook.margin)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
            }
            .background(Notebook.surface)
            .toolbar(.hidden, for: .navigationBar)
            .presentationDragIndicator(.visible)
            .onAppear { model.loadDocuments() }
        }
    }

    @ViewBuilder
    private func field<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .font(.dm(16))
            .padding(.vertical, 12).padding(.horizontal, 14)
            .notebookOutline(RoundedRectangle(cornerRadius: Notebook.smallRadius))
    }

    @ViewBuilder
    private func documentRow(_ row: DocumentRow) -> some View {
        if let url = try? model.shareURL(for: row) {
            ShareLink(item: url) {
                Label(row.reference.fileName, systemImage: "doc.fill").tint(Notebook.accentInk)
            }
        } else {
            Label(row.reference.fileName, systemImage: "doc")
                .foregroundStyle(Notebook.muted)
        }
    }
}
