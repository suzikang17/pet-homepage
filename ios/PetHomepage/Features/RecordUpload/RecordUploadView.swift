// ios/PetHomepage/Features/RecordUpload/RecordUploadView.swift
import PhotosUI
import SwiftUI
import UIKit
import UniformTypeIdentifiers

/// "Scan a record" — pick a PDF or a photo, send it to /api/extract, review what
/// Claude parsed, and save it into the right records. The load-bearing flow lives in
/// RecordUploadViewModel (fully tested); this view adds the picker + the brand UI.
struct RecordUploadView: View {
    @State private var model: RecordUploadViewModel
    @State private var picked: Picked?
    @State private var photoItem: PhotosPickerItem?
    @State private var showPDFImporter = false
    @State private var loadingFile = false
    @Environment(\.dismiss) private var dismiss

    init(extractionService: ExtractionService, ingestionService: RecordIngestionService) {
        _model = State(initialValue: RecordUploadViewModel(
            extractionService: extractionService,
            ingestionService: ingestionService
        ))
    }

    private struct Picked: Equatable {
        let data: Data
        let fileName: String
        let mimeType: String
    }

    var body: some View {
        NavigationStack {
            List {
                content
            }
            .navigationTitle("Scan a record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .notebookSheet()
            .fileImporter(isPresented: $showPDFImporter, allowedContentTypes: [.pdf]) { handlePDF($0) }
            .onChange(of: photoItem) { _, item in if let item { loadPhoto(item) } }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.state {
        case .idle:
            if let picked {
                NotebookSection("Selected") {
                    Label(picked.fileName, systemImage: icon(for: picked.mimeType))
                        .foregroundStyle(Notebook.text)
                }
                actionRow("Extract details") {
                    Task { await model.extract(fileData: picked.data, fileName: picked.fileName, mimeType: picked.mimeType) }
                }
                NotebookSection { Button("Choose a different file") { self.picked = nil } }
            } else {
                NotebookSection {
                    Text("Upload a vet bill, lab result, or vaccination record — the AI pulls out the details and files them for you.")
                        .font(.dm(13, relativeTo: .footnote)).foregroundStyle(Notebook.muted)
                }
                NotebookSection("Choose a record") {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Photo of a record", systemImage: "photo")
                    }
                    Button { showPDFImporter = true } label: {
                        Label("PDF document", systemImage: "doc")
                    }
                }
                if loadingFile {
                    NotebookSection { HStack { ProgressView(); Text("Loading…").foregroundStyle(Notebook.muted) } }
                }
            }

        case .extracting:
            NotebookSection { HStack { ProgressView(); Text("Reading the record…").foregroundStyle(Notebook.muted) } }

        case .parsed(let results):
            NotebookSection("Found \(results.count) record\(results.count == 1 ? "" : "s")") {
                ForEach(Array(results.enumerated()), id: \.offset) { _, r in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(r.title).font(.dm(16, .bold, relativeTo: .headline)).foregroundStyle(Notebook.text)
                        Text(prettyType(r.eventType)).font(.dm(12, .bold, relativeTo: .caption)).foregroundStyle(Notebook.accentInk)
                        if let notes = r.notes {
                            Text(notes).font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                        }
                    }
                }
            }
            actionRow("Save to records") {
                Task { if let p = picked { await model.confirmSave(fileData: p.data, fileName: p.fileName) } }
            }

        case .saved(let outcomes):
            NotebookSection {
                Label("Saved \(outcomes.count) record\(outcomes.count == 1 ? "" : "s")", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Notebook.ok)
                Button("Done") { dismiss() }
            }

        case .failed(let message):
            NotebookSection {
                Label("Couldn’t extract", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(Notebook.danger)
                Text(message).font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                Text("Check the endpoint + secret under Settings if this keeps failing.")
                    .font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                Button("Try again") { model.state = .idle; picked = nil }
            }
        }
    }

    private func actionRow(_ title: String, action: @escaping () -> Void) -> some View {
        NotebookSection {
            Button(action: action) { Text(title).frame(maxWidth: .infinity) }
                .buttonStyle(NotebookPillStyle(expands: true))
        }
        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
        .listRowBackground(Color.clear)
    }

    private func handlePDF(_ result: Result<URL, Error>) {
        guard case let .success(url) = result else { return }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            model.state = .failed("Couldn’t read that PDF."); return
        }
        picked = Picked(data: data, fileName: url.lastPathComponent, mimeType: "application/pdf")
    }

    private func loadPhoto(_ item: PhotosPickerItem) {
        loadingFile = true
        Task {
            defer { loadingFile = false }
            // Re-encode to JPEG so the upload is always a server-supported type (iPhone photos are often HEIC).
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let jpeg = image.jpegData(compressionQuality: 0.85)
            else {
                model.state = .failed("Couldn’t read that photo."); return
            }
            picked = Picked(data: jpeg, fileName: "record-\(Int(Date().timeIntervalSince1970)).jpg", mimeType: "image/jpeg")
        }
    }

    private func icon(for mime: String) -> String { mime == "application/pdf" ? "doc.fill" : "photo.fill" }

    private func prettyType(_ t: ExtractionEventType) -> String {
        t.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}
