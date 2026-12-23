// ios/PetHomepage/Features/Health/EpisodeDetailView.swift
import SwiftUI

struct EpisodeDetailView: View {
    @State private var model: EpisodeDetailViewModel

    init(episode: LogEntry,
         logStore: LogStore,
         entryStore: SymptomEntryStore) {
        _model = State(initialValue: EpisodeDetailViewModel(
            episode: episode,
            logStore: logStore,
            entryStore: entryStore
        ))
    }

    var body: some View {
        List {
            NotebookSection("Episode") {
                LabeledContent("Category", value: model.episode.category.displayName)
                LabeledContent("Started", value: model.episode.performedAt.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Status", value: model.isResolved ? "Resolved" : "Active")
                if let resolvedAt = model.episode.resolvedAt {
                    LabeledContent("Resolved", value: resolvedAt.formatted(date: .abbreviated, time: .omitted))
                }
                if !model.isResolved {
                    Button("Resolve episode") { try? model.resolve() }
                }
            }
            NotebookSection("Daily entries") {
                if model.entries.isEmpty {
                    Text("No entries yet").foregroundStyle(.secondary)
                }
                ForEach(model.entries, id: \.id) { entry in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(entry.severity.displayName).font(.dm(16, .bold, relativeTo: .headline))
                            Spacer()
                            Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                                .font(.dm(12, relativeTo: .caption)).foregroundStyle(.secondary)
                        }
                        if let note = entry.note { Text(note).font(.dm(14, relativeTo: .subheadline)) }
                        if let cause = entry.suspectedCause {
                            Text("Suspected: \(cause)").font(.dm(12, relativeTo: .caption)).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            NotebookSection("Add entry") {
                DatePicker("Date", selection: $model.newDate, displayedComponents: .date)
                Picker("Severity", selection: $model.newSeverity) {
                    ForEach(Severity.allCases) { severity in
                        Text(severity.displayName).tag(severity)
                    }
                }
                TextField("Note (optional)", text: $model.newNote)
                TextField("Suspected cause (optional)", text: $model.newSuspectedCause)
                Button("Add entry") { try? model.addEntry() }
            }
        }
        .navigationTitle(model.episode.title ?? model.episode.category.displayName)
        .notebookSheet()
    }
}
