// ios/PetHomepage/Features/Activities/ActivityTypesView.swift
import SwiftUI

struct ActivityTypesView: View {
    @State private var model: ActivityTypesViewModel
    @State private var editingType: ActivityType?
    @Environment(\.dismiss) private var dismiss

    init(store: ActivityStore) {
        _model = State(initialValue: ActivityTypesViewModel(store: store))
    }

    var body: some View {
        List {
            ForEach(ActivityCategory.allCases) { category in
                let typesInCategory = model.types.filter { $0.category == category }
                if !typesInCategory.isEmpty {
                    NotebookSection(category.displayName) {
                        ForEach(typesInCategory) { type in
                            Button { editingType = type } label: {
                                HStack {
                                    Label(type.name, systemImage: type.iconName)
                                        .foregroundStyle(Notebook.text)
                                    Spacer()
                                    Text(type.defaultIntervalDays > 0 ? "every \(type.defaultIntervalDays)d" : "no repeat")
                                        .font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                                    Image(systemName: "chevron.right")
                                        .font(.dm(11, relativeTo: .caption2)).foregroundStyle(Notebook.muted)
                                }
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) { model.archive(type) } label: {
                                    Label("Archive", systemImage: "archivebox")
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Activity types")
        .notebookSheet()
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
        .onAppear { model.reload() }
        .sheet(item: $editingType, onDismiss: { model.reload() }) { type in
            ActivityTypeEditView(type: type) { name, category, iconName, intervalDays, reminderHour, reminderMinute in
                model.update(type, name: name, category: category, iconName: iconName,
                             defaultIntervalDays: intervalDays,
                             reminderHour: reminderHour, reminderMinute: reminderMinute)
            }
        }
    }
}
