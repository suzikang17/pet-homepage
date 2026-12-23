// ios/PetHomepage/Features/PetProfile/PetSwitcherView.swift
import SwiftUI
import UIKit

/// Sheet listing every pet with an avatar thumbnail (or paw placeholder), name, species, and a
/// checkmark on the active one. Tapping a row hands the pet back to the caller and dismisses —
/// switching itself (plus seeding + refresh) is the Home screen's job.
struct PetSwitcherView: View {
    let pets: [Pet]
    let activePetID: UUID?
    let onSelect: (Pet) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List(pets) { pet in
                Button {
                    onSelect(pet)
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        avatarThumbnail(for: pet)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(pet.name).font(.dm(15, .medium)).foregroundStyle(Notebook.text)
                            Text(pet.species.capitalized).font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                        }
                        Spacer()
                        if pet.id == activePetID {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Notebook.accentInk)
                                .accessibilityIdentifier("petSwitcherCheckmark")
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("petSwitcherRow.\(pet.name)")
                // SwiftUI flattens a Button's children into one accessibility element, hiding
                // the checkmark image from XCUITest — expose active-ness as the row's value.
                .accessibilityValue(pet.id == activePetID ? "active" : "")
            }
            .navigationTitle("Switch pet")
            .navigationBarTitleDisplayMode(.inline)
            .notebookSheet()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    @ViewBuilder
    private func avatarThumbnail(for pet: Pet) -> some View {
        if let data = pet.photoData, let ui = UIImage(data: data) {
            Image(uiImage: ui)
                .resizable()
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
        } else {
            Image(systemName: "pawprint.fill")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 44, height: 44)
                .background(Notebook.accentSoft, in: Circle())
        }
    }
}

/// Small add-pet form: name (required) + species (defaults "dog"). Self-contained sheet, hands
/// the trimmed values back through `onSave` — the parent decides how to create + activate + seed.
struct AddPetSheet: View {
    let onSave: (_ name: String, _ species: String) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var species = "dog"

    private var trimmedName: String { name.trimmingCharacters(in: .whitespaces) }

    var body: some View {
        NotebookFormSheet(
            title: "Add pet",
            systemImage: "pawprint.fill",
            confirmTitle: "Add",
            confirmDisabled: trimmedName.isEmpty,
            onCancel: { dismiss() },
            onConfirm: {
                let trimmedSpecies = species.trimmingCharacters(in: .whitespaces)
                onSave(trimmedName, trimmedSpecies.isEmpty ? "dog" : trimmedSpecies)
                dismiss()
            }
        ) {
            NotebookSection("Pet") {
                TextField("Name", text: $name)
                    .accessibilityIdentifier("addPetNameField")
                TextField("Species", text: $species)
            }
        }
    }
}
