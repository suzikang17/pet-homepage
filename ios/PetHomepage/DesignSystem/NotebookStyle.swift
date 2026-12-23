// ios/PetHomepage/DesignSystem/NotebookStyle.swift
import CoreText
import SwiftUI
import UIKit

// The "notebook" look, ported from the NoteBook app (itself a translation of Cliphy): white
// paper, 1.5 pt ink outlines, a hard unblurred shadow on the few heavy elements only, small
// radii, DM Sans, uppercase section labels, and flat rows split by hairlines.
//
// Neutrals and status colours are NoteBook's; the accent stays this app's yellow. Only Home uses
// it so far. Every other screen is still on `Theme`, so these are separate tokens rather than
// edits to it.
enum Notebook {
    static let lineWidth: CGFloat = 1.5
    static let cardRadius: CGFloat = 10
    static let smallRadius: CGFloat = 8
    static let margin: CGFloat = 16

    static let surface = Color(light: 0xFFFFFF, dark: 0x282828)
    /// Faintly yellow card surface.
    static let card = Color(light: 0xFFF9E8, dark: 0x32302F)
    static let text = Color(light: 0x282828, dark: 0xEBDBB2)
    static let muted = Color(light: 0x665C54, dark: 0xA89984)
    static let hairline = Color(light: 0xE5E7EB, dark: 0x3C3836)
    /// Outlines and rules.
    static let line = Color(light: 0x282828, dark: 0x665C54)
    /// The hard shadow: ink in light, white at 12% in dark.
    static let shadow = Color(uiColor: UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(white: 1, alpha: 0.12)
            : UIColor(red: 0x28 / 255, green: 0x28 / 255, blue: 0x28 / 255, alpha: 1)
    })
    /// Yellow, for fills. Content on top uses `Theme.onBrand`.
    static let accent = Theme.primary
    /// The accent as text or an icon on the page: amber on white, yellow on charcoal.
    static let accentInk = Color(light: 0x8F6200, dark: 0xFFC53D)
    static let accentSoft = Color(light: 0xFFF0C7, dark: 0x3A3420)
    static let ok = Color(light: 0x79740E, dark: 0xB8BB26)
    static let danger = Color(light: 0x9D0006, dark: 0xFB4934)
}

// MARK: - DM Sans

/// Bundled under Resources/Fonts and registered on first use, so Info.plist needs no font list.
/// Falls back to the system font if registration fails.
enum DMSans {
    enum Weight: String, CaseIterable {
        case regular = "DMSans-Regular"
        case medium = "DMSans-Medium"
        case bold = "DMSans-Bold"

        var system: Font.Weight {
            switch self {
            case .regular: .regular
            case .medium: .medium
            case .bold: .bold
            }
        }
    }

    static let isAvailable: Bool = {
        for weight in Weight.allCases {
            guard let url = Bundle.main.url(forResource: weight.rawValue, withExtension: "ttf") else {
                return false
            }
            // The return value is ignored: "already registered" reports as a failure. Whether
            // the faces resolve below is what matters.
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return Weight.allCases.allSatisfy { UIFont(name: $0.rawValue, size: 12) != nil }
    }()
}

extension Font {
    /// DM Sans at `size`, scaled with Dynamic Type like `style`.
    static func dm(_ size: CGFloat, _ weight: DMSans.Weight = .regular,
                   relativeTo style: Font.TextStyle = .body) -> Font {
        DMSans.isAvailable
            ? .custom(weight.rawValue, size: size, relativeTo: style)
            : .system(style).weight(weight.system)
    }
}

// MARK: - Outlines and shadow

extension View {
    /// Fill, ink outline and optional hard shadow (an offset copy of the shape).
    func notebookOutline<S: InsettableShape>(_ shape: S, fill: Color = Notebook.surface,
                                             shadow: Bool = false) -> some View {
        self
            .background(shape.fill(fill))
            .overlay(shape.strokeBorder(Notebook.line, lineWidth: Notebook.lineWidth)
                .allowsHitTesting(false))
            .background(shape.fill(shadow ? Notebook.shadow : .clear).offset(x: 2, y: 2))
    }

    /// Caps Dynamic Type for labels, chips and the page title, so they don't crowd out the
    /// content, which keeps scaling fully.
    func notebookChromeText() -> some View { dynamicTypeSize(...DynamicTypeSize.xLarge) }
}

// MARK: - Components

/// Large bold title, one-line subtitle, and a hard rule underneath.
struct NotebookPageHeader<Trailing: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.dm(28, .bold, relativeTo: .largeTitle))
                    .foregroundStyle(Notebook.text)
                    .accessibilityAddTraits(.isHeader)
                Text(subtitle)
                    .font(.dm(13, relativeTo: .subheadline))
                    .foregroundStyle(Notebook.muted)
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            trailing
        }
        .notebookChromeText()
        .padding(.horizontal, Notebook.margin)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Notebook.surface)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Notebook.line).frame(height: Notebook.lineWidth)
        }
    }
}

/// Uppercase 11 pt bold label above a group.
struct NotebookSectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.uppercased())
            .font(.dm(11, .bold, relativeTo: .caption2))
            .tracking(0.6)
            .foregroundStyle(Notebook.muted)
            .notebookChromeText()
            .accessibilityAddTraits(.isHeader)
            .accessibilityLabel(text)
    }
}

/// Icon, title and a small trailing view, with a hairline underneath.
struct NotebookRow<Trailing: View>: View {
    let title: String
    let systemImage: String
    var divider = true
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 22)
            Text(title)
                .font(.dm(15, .medium))
                .foregroundStyle(Notebook.text)
                .lineLimit(1)
            Spacer(minLength: 8)
            trailing
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) {
            if divider { Rectangle().fill(Notebook.hairline).frame(height: 1) }
        }
    }
}

/// When something is due. Late and due-today are the two states worth acting on, so they get a
/// chip; everything else is quiet text.
struct NotebookDueBadge: View {
    let state: DueState

    var body: some View {
        Group {
            switch state {
            case .overdue:
                label.foregroundStyle(Notebook.danger)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .overlay(Capsule().strokeBorder(Notebook.danger, lineWidth: 1))
            case .dueToday:
                label.foregroundStyle(Theme.onBrand)
                    .padding(.horizontal, 7).padding(.vertical, 3)
                    .background(Capsule().fill(Notebook.accent))
                    .overlay(Capsule().strokeBorder(Notebook.line, lineWidth: 1))
            case .dueIn, .noCadence:
                label.foregroundStyle(Notebook.muted).padding(.vertical, 3)
            }
        }
        .notebookChromeText()
    }

    private var label: some View {
        Text(state.badgeText)
            .font(.dm(11, .bold, relativeTo: .caption2))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }
}
