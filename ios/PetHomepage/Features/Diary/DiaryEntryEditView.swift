// ios/PetHomepage/Features/Diary/DiaryEntryEditView.swift
import SwiftUI

struct DiaryEntryEditView: View {
    @State private var model: DiaryEntryEditViewModel
    @Environment(\.dismiss) private var dismiss

    init(logStore: LogStore, editing: LogEntry?) {
        _model = State(initialValue: DiaryEntryEditViewModel(logStore: logStore, editing: editing))
    }

    var body: some View {
        NotebookFormSheet(
            title: "Diary entry",
            systemImage: "book.fill",
            confirmDisabled: !model.isValid,
            onCancel: { dismiss() },
            onConfirm: { try? model.save(); dismiss() }
        ) {
            NotebookSection("When") {
                DatePicker("Date", selection: $model.date, displayedComponents: .date)
            }
            NotebookSection("Note") {
                TextField("What happened today…", text: $model.note, axis: .vertical)
                    .lineLimit(3...8)
            }
            PendingPhotoSection(
                existing: model.existingPhotos,
                pending: model.pendingPhotos,
                onPick: { model.addPickedPhoto($0) },
                onDeleteExisting: { model.deleteExisting($0) },
                onRemovePending: { model.removePending(at: $0) }
            )
        }
    }
}
