// ios/PetHomepage/Features/VetVisits/VetVisitEditView.swift
import SwiftUI

struct VetVisitEditView: View {
    @State private var model: VetVisitEditViewModel
    @Environment(\.dismiss) private var dismiss

    init(logStore: LogStore, dueScheduler: DueReminderScheduler, cadenceMonths: Int,
         veterinarianStore: VeterinarianStore, editing: LogEntry?, initialPhoto: Data? = nil) {
        _model = State(initialValue: VetVisitEditViewModel(logStore: logStore, dueScheduler: dueScheduler,
                                                           cadenceMonths: cadenceMonths,
                                                           veterinarianStore: veterinarianStore, editing: editing,
                                                           initialPhoto: initialPhoto))
    }

    var body: some View {
        NotebookFormSheet(
            title: "Vet visit",
            systemImage: "stethoscope",
            onCancel: { dismiss() },
            onConfirm: { Task { try? await model.save(); dismiss() } }
        ) {
            NotebookSection("Visit") {
                DatePicker("Date", selection: $model.occurredAt, displayedComponents: .date)
                TextField("Clinic", text: $model.clinicName)
                TextField("Vet", text: $model.vetName)
                TextField("Reason", text: $model.reason)
            }
            VetPickerSection(vets: model.availableVets, selected: $model.selectedVet)
            NotebookSection("Outcome") {
                TextField("Diagnosis", text: $model.diagnosis)
                TextField("Treatment notes", text: $model.treatmentNotes)
            }
            NotebookSection("Next visit") {
                Toggle("Schedule next visit", isOn: $model.hasNextVisit)
                if model.hasNextVisit {
                    DatePicker("Next visit", selection: $model.nextVisitDate, displayedComponents: .date)
                }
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
