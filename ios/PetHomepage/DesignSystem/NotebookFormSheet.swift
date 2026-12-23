// ios/PetHomepage/DesignSystem/NotebookFormSheet.swift
import SwiftUI

/// Header for modal sheets: Cancel and an optional confirm pill above a bold title, with the
/// ink rule underneath.
struct SheetHeader: View {
    let title: String
    var systemImage: String? = nil
    var confirmTitle: String = "Save"
    var confirmDisabled: Bool = false
    let onCancel: () -> Void
    var onConfirm: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button("Cancel", action: onCancel)
                    .font(.dm(16, .medium))
                    .foregroundStyle(Notebook.accentInk)
                    .accessibilityIdentifier("sheet.cancel")
                Spacer()
                if let onConfirm {
                    Button(confirmTitle, action: onConfirm)
                        .buttonStyle(NotebookPillStyle(compact: true))
                        .disabled(confirmDisabled)
                        .accessibilityIdentifier("sheet.save")
                }
            }
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Notebook.accentInk)
                }
                Text(title)
                    .font(.dm(24, .bold, relativeTo: .title))
                    .foregroundStyle(Notebook.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .notebookChromeText()
        .padding(.horizontal, Notebook.margin)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Notebook.surface)
        .overlay(alignment: .bottom) { NotebookRule() }
    }
}

/// A list section to attach a veterinarian to a record. Shows a hint when the care team is empty.
struct VetPickerSection: View {
    let vets: [Veterinarian]
    @Binding var selected: Veterinarian?

    var body: some View {
        NotebookSection("Veterinarian") {
            if vets.isEmpty {
                Text("Add vets in the Care Team tab to attach one.")
                    .font(.dm(13, relativeTo: .footnote))
                    .foregroundStyle(Notebook.muted)
            } else {
                Picker("Vet", selection: $selected) {
                    Text("None").tag(Veterinarian?.none)
                    ForEach(vets) { vet in
                        Text(vet.name).tag(Veterinarian?.some(vet))
                    }
                }
            }
        }
    }
}

/// A modal scaffold for the add/edit sheets: a SheetHeader above a flat list.
/// Pass the list's sections in the trailing `content` builder.
struct NotebookFormSheet<Content: View>: View {
    let title: String
    var systemImage: String? = nil
    var confirmTitle: String = "Save"
    var confirmDisabled: Bool = false
    let onCancel: () -> Void
    let onConfirm: () -> Void
    @ViewBuilder var content: Content

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SheetHeader(title: title, systemImage: systemImage,
                            confirmTitle: confirmTitle, confirmDisabled: confirmDisabled,
                            onCancel: onCancel, onConfirm: onConfirm)
                List { content }
            }
            .notebookList()
            .toolbar(.hidden, for: .navigationBar)
        }
        .presentationDragIndicator(.hidden)
    }
}
