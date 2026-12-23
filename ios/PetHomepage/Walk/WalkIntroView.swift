// ios/PetHomepage/Walk/WalkIntroView.swift
import SwiftUI

/// One-time first-launch introduction to walk auto-detection. Shown once ever
/// (walk.introShown); [Set up] chains into the Walk detection settings sheet via the
/// pending-flag/onDismiss pattern the app already uses for sheet handoffs.
struct WalkIntroView: View {
    let onSetUp: () -> Void
    let onLater: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)
            Image(systemName: "figure.walk.motion")
                .font(.system(size: 40, weight: .bold))
                .foregroundStyle(Notebook.onAccent)
                .frame(width: 88, height: 88)
                .notebookOutline(RoundedRectangle(cornerRadius: Notebook.cardRadius),
                                 fill: Notebook.accent, shadow: true)
                .padding(.bottom, 24)

            Text("Walks that log themselves")
                .font(.dm(22, .bold, relativeTo: .title2))
                .foregroundStyle(Notebook.text)
                .multilineTextAlignment(.center)
                .padding(.bottom, 20)

            VStack(alignment: .leading, spacing: 14) {
                introRow(icon: "bell.badge", text: "Get a prompt when a walk starts — no need to remember to log it")
                introRow(icon: "house", text: "The walk ends itself the moment you're back home")
                introRow(icon: "checklist", text: "Scheduled walks get checked off with real start and end times")
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 24)

            VStack(spacing: 10) {
                Button(action: onSetUp) {
                    Text("Set up (2 min)")
                }
                .buttonStyle(NotebookPillStyle(expands: true))
                Button("Maybe later", action: onLater)
                    .font(.dm(14, .bold, relativeTo: .subheadline))
                    .foregroundStyle(Notebook.muted)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 20)
        }
        .background(Notebook.surface)
        .interactiveDismissDisabled(false)
    }

    private func introRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 30, height: 30)
                .background(Notebook.accentSoft, in: RoundedRectangle(cornerRadius: Notebook.smallRadius, style: .continuous))
            Text(text)
                .font(.dm(14, relativeTo: .subheadline))
                .foregroundStyle(Notebook.text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
