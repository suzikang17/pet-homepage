// ios/PetHomepage/Features/PetProfile/PetHeroCard.swift
import SwiftUI

/// The active pet: today's photo above a name strip. Home's one heavy element, so the only one
/// with the hard shadow. Without a photo it is just the strip, led by the species symbol.
struct PetHeroCard: View {
    let name: String
    let speciesIcon: String
    let photo: Image?
    let onPetActions: () -> Void

    private let shape = RoundedRectangle(cornerRadius: Notebook.cardRadius)

    var body: some View {
        VStack(spacing: 0) {
            if let photo {
                Color.clear
                    .frame(height: 210)
                    .overlay { photo.resizable().scaledToFill() }
                    .clipped()
                    // `scaledToFill` overflows its frame; clipping hides that but still hit-tests.
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                Rectangle().fill(Notebook.line).frame(height: Notebook.lineWidth)
            }
            HStack(spacing: 12) {
                if photo == nil {
                    Image(systemName: speciesIcon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Notebook.accentInk)
                        .frame(width: 48, height: 48)
                        .notebookOutline(Circle(), fill: Notebook.accentSoft)
                        .accessibilityHidden(true)
                }
                Text(name.uppercased())
                    .font(.dm(20, .bold, relativeTo: .title3))
                    .tracking(0.4)
                    .foregroundStyle(Notebook.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 8)
                Button(action: onPetActions) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Notebook.onAccent)
                        .frame(width: 44, height: 44)
                        .notebookOutline(Circle(), fill: Notebook.accent)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Change photo or pet")
                .accessibilityIdentifier("heroAvatarButton")
            }
            .padding(14)
        }
        .background(Notebook.card)
        .clipShape(shape)
        .notebookOutline(shape, fill: Notebook.card, shadow: true)
    }
}
