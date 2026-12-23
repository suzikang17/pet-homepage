// ios/PetHomepage/Features/CareTeam/VetEditView.swift
import SwiftUI

struct VetEditView: View {
    @State private var model: VetEditViewModel
    @State private var showContacts = false
    @Environment(\.dismiss) private var dismiss

    init(store: VeterinarianStore, editing: Veterinarian?) {
        _model = State(initialValue: VetEditViewModel(store: store, editing: editing))
    }

    var body: some View {
        NotebookFormSheet(
            title: "Veterinarian",
            systemImage: "stethoscope",
            confirmDisabled: !model.isValid,
            onCancel: { dismiss() },
            onConfirm: { try? model.save(); dismiss() }
        ) {
            NotebookSection {
                Button {
                    showContacts = true
                } label: {
                    Label("Import from Contacts", systemImage: "person.crop.circle.badge.plus")
                }
            }
            NotebookSection("Vet") {
                TextField("Name", text: $model.name)
                TextField("Clinic", text: $model.clinic)
            }
            NotebookSection("Contact") {
                TextField("Phone", text: $model.phone)
                    .keyboardType(.phonePad)
                TextField("Email", text: $model.email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                TextField("Website", text: $model.website)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
            }
            NotebookSection("Address") {
                TextField("Address", text: $model.address, axis: .vertical)
            }
            NotebookSection("Notes") {
                TextField("Notes", text: $model.notes, axis: .vertical)
            }
        }
        .background(
            ContactPicker(
                isPresented: $showContacts,
                onPick: { model.apply(contact: $0) }
            )
        )
    }
}
