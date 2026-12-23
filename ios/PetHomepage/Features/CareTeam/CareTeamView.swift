// ios/PetHomepage/Features/CareTeam/CareTeamView.swift
import SwiftUI

/// The Care Team tab: the pet's veterinarians. Add/edit/delete here; attach them to vet visits,
/// vaccines, and medications from those records' edit sheets.
struct CareTeamView: View {
    @State private var model: CareTeamViewModel
    @State private var editTarget: Veterinarian?
    @State private var addVet = false
    private let store: VeterinarianStore

    init(store: VeterinarianStore) {
        self.store = store
        _model = State(initialValue: CareTeamViewModel(store: store))
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    NotebookPageHeader(
                        title: "Care Team",
                        subtitle: model.vets.isEmpty ? "Your vets" : "\(model.vets.count) vet\(model.vets.count == 1 ? "" : "s")"
                    )
                    content
                }
                addButton
            }
            .background(Notebook.surface)
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { model.load() }
            .sheet(isPresented: $addVet, onDismiss: { model.load() }) {
                VetEditView(store: store, editing: nil)
            }
            .sheet(item: $editTarget, onDismiss: { model.load() }) { vet in
                VetEditView(store: store, editing: vet)
            }
        }
    }

    /// Floating add button — bottom-trailing, matching the Timeline + Diary.
    private var addButton: some View {
        Button { addVet = true } label: {
            Image(systemName: "plus")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Notebook.onAccent)
                .frame(width: 60, height: 60)
                .notebookOutline(Circle(), fill: Notebook.accent, shadow: true)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add vet")
        .padding(.trailing, 22)
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private var content: some View {
        if model.vets.isEmpty {
            NotebookEmptyState(
                title: "No vets yet",
                systemImage: "stethoscope",
                message: "Tap + to add your vet, then attach them to visits, vaccines, and meds."
            )
        } else {
            List {
                ForEach(model.vets) { vet in
                    Button { editTarget = vet } label: { row(vet) }
                        .buttonStyle(.plain)
                        .listRowBackground(Notebook.surface)
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) { model.delete(vet) } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func row(_ vet: Veterinarian) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "stethoscope")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 38, height: 38)
                .background(Notebook.accentSoft, in: RoundedRectangle(cornerRadius: Notebook.smallRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(vet.name).font(.dm(15, .medium)).foregroundStyle(Notebook.text)
                if let clinic = vet.clinic, !clinic.isEmpty {
                    Text(clinic).font(.dm(12, relativeTo: .caption)).foregroundStyle(Notebook.muted)
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
