// ios/PetHomepage/Features/Vaccinations/VaccinationEditView.swift
import SwiftUI

struct VaccinationEditView: View {
    @State private var model: VaccinationEditViewModel
    @Environment(\.dismiss) private var dismiss

    init(logStore: LogStore, dueScheduler: DueReminderScheduler,
         veterinarianStore: VeterinarianStore, editing: LogEntry?, initialPhoto: Data? = nil) {
        _model = State(initialValue: VaccinationEditViewModel(logStore: logStore, dueScheduler: dueScheduler,
                                                              veterinarianStore: veterinarianStore,
                                                              editing: editing, initialPhoto: initialPhoto))
    }

    var body: some View {
        NotebookFormSheet(
            title: "Vaccine",
            systemImage: "syringe",
            confirmDisabled: !model.isValid,
            onCancel: { dismiss() },
            onConfirm: { Task { try? await model.save(); dismiss() } }
        ) {
            NotebookSection("Details") {
                TextField("Name", text: $model.vaccineName)
                DatePicker("Administered", selection: $model.administeredAt, displayedComponents: .date)
                TextField("Lot number", text: $model.lotNumber)
                TextField("Administered by", text: $model.administeredBy)
            }
            VetPickerSection(vets: model.availableVets, selected: $model.selectedVet)
            NotebookSection("Next due") {
                Toggle("Schedule next due", isOn: $model.hasNextDue)
                if model.hasNextDue {
                    DatePicker("Due", selection: $model.nextDueAt, displayedComponents: .date)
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
