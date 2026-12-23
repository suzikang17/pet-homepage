// ios/PetHomepage/Walk/WalkSetupCard.swift
import SwiftUI

/// Dismissible Schedule card nudging auto-detect setup, shown while a walk-marked slot
/// exists but detection isn't configured. "Not now" dismisses permanently — Settings →
/// Walk detection remains the home for setup.
struct WalkSetupCard: View {
    let onSetUp: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "location.magnifyingglass")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 38, height: 38)
                .background(Notebook.accentSoft,
                            in: RoundedRectangle(cornerRadius: Notebook.smallRadius, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Walks can log themselves")
                    .font(.dm(14, .bold, relativeTo: .subheadline))
                    .foregroundStyle(Notebook.text)
                Text("Prompted when you head out, done when you're home.")
                    .font(.dm(12, relativeTo: .caption))
                    .foregroundStyle(Notebook.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            VStack(spacing: 6) {
                Button("Set up") { onSetUp() }
                    .buttonStyle(NotebookPillStyle(compact: true))
                Button("Not now") { onDismiss() }
                    .font(.dm(11, .bold, relativeTo: .caption2))
                    .foregroundStyle(Notebook.muted)
            }
        }
        .padding(12)
        .notebookOutline(RoundedRectangle(cornerRadius: Notebook.cardRadius), fill: Notebook.card)
        .accessibilityIdentifier("walkSetupCard")
    }
}
