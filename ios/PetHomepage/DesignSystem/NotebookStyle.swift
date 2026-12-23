// ios/PetHomepage/DesignSystem/NotebookStyle.swift
import CoreText
import SwiftUI
import UIKit

// The "notebook" look, ported from the NoteBook app (itself a translation of Cliphy): white
// paper, 1.5 pt ink outlines, a hard unblurred shadow on the few heavy elements only, small
// radii, DM Sans, uppercase section labels, and flat rows split by hairlines.
//
// Neutrals and status colours are NoteBook's; the accent is this app's yellow. Yellow is too pale
// for white text on top, or for coloured text on white, so it is split into `accent` (fills),
// `onAccent` (content on a fill) and `accentInk` (text and icons on the page).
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
    /// Yellow, for fills. Content on top uses `onAccent`.
    static let accent = Color(hex: 0xFFC53D)
    static let onAccent = Color(hex: 0x3D2E12)
    /// The accent as text or an icon on the page: amber on white, yellow on charcoal.
    static let accentInk = Color(light: 0x8F6200, dark: 0xFFC53D)
    static let accentSoft = Color(light: 0xFFF0C7, dark: 0x3A3420)
    static let ok = Color(light: 0x79740E, dark: 0xB8BB26)
    static let danger = Color(light: 0x9D0006, dark: 0xFB4934)
    /// Swipe-action fills. Fixed, because the system draws white labels on them in both modes.
    static let swipeEdit = Color(hex: 0x8F6200)
    static let swipeDone = Color(hex: 0x79740E)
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
            NotebookRule()
        }
    }
}

extension NotebookPageHeader where Trailing == EmptyView {
    init(title: String, subtitle: String) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

/// The ink rule under headers.
struct NotebookRule: View {
    var body: some View {
        Rectangle().fill(Notebook.line).frame(height: Notebook.lineWidth)
    }
}

/// A plain icon button for page headers, with a 44 pt target.
struct NotebookHeaderButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { NotebookHeaderIcon(systemImage: systemImage) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

/// The header's "+", which opens a menu.
struct NotebookAddMenu<Items: View>: View {
    @ViewBuilder var items: Items

    var body: some View {
        Menu { items } label: { NotebookHeaderIcon(systemImage: "plus") }
            .accessibilityLabel("Add")
            .accessibilityIdentifier("heroAddButton")
    }
}

private struct NotebookHeaderIcon: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Notebook.text)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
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
                label.foregroundStyle(Notebook.onAccent)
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

/// An outlined card.
struct NotebookCard<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(Notebook.margin)
            .frame(maxWidth: .infinity, alignment: .leading)
            .notebookOutline(RoundedRectangle(cornerRadius: Notebook.cardRadius))
    }
}

/// A label + trailing control row, used inside cards.
struct FieldRow<Trailing: View>: View {
    let label: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack {
            Text(label).font(.dm(16, .medium)).foregroundStyle(Notebook.text)
            Spacer(minLength: 12)
            trailing
        }
        .padding(.vertical, 12)
    }
}

/// An outlined pill. Primary is yellow with a small hard shadow it presses into.
struct NotebookPillStyle: ButtonStyle {
    var primary = true
    var compact = false
    /// Fills the available width, for a screen's main action.
    var expands = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        // Disabled is flat: a hard shadow would show through a faded fill.
        let raised = primary && isEnabled
        configuration.label
            .font(.dm(compact ? 13 : 16, .bold, relativeTo: compact ? .footnote : .body))
            .foregroundStyle(!isEnabled ? Notebook.muted : primary ? Notebook.onAccent : Notebook.text)
            .lineLimit(1)
            .padding(.horizontal, compact ? 14 : 18)
            .padding(.vertical, compact ? 7 : 13)
            .frame(maxWidth: expands ? .infinity : nil)
            .background(Capsule().fill(raised ? Notebook.accent : Notebook.surface))
            .overlay(Capsule().strokeBorder(isEnabled ? Notebook.line : Notebook.hairline,
                                            lineWidth: Notebook.lineWidth))
            .offset(x: primary && pressed ? 2 : 0, y: primary && pressed ? 2 : 0)
            .background(Capsule().fill(raised ? Notebook.shadow : .clear).offset(x: 2, y: 2))
            .opacity(pressed && !primary ? 0.6 : 1)
            .contentShape(Capsule())
            .notebookChromeText()
    }
}

/// An outlined circle with a symbol, a bold title and a muted line.
struct NotebookEmptyState: View {
    let title: String
    let systemImage: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Notebook.accentInk)
                .frame(width: 64, height: 64)
                .notebookOutline(Circle(), fill: Notebook.accentSoft)
                .padding(.bottom, 4)
                .accessibilityHidden(true)
            Text(title)
                .font(.dm(18, .bold, relativeTo: .headline))
                .foregroundStyle(Notebook.text)
            Text(message)
                .font(.dm(14, relativeTo: .subheadline))
                .foregroundStyle(Notebook.muted)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Lists

/// A `List` section in the flat look: an uppercase label, rows on the page colour, hairlines.
struct NotebookSection<Content: View, Footer: View>: View {
    private let title: String?
    private let edgeToEdge: Bool
    private let content: Content
    private let footer: Footer

    /// `edgeToEdge` rows get no insets, for content that brings its own margins, such as a
    /// horizontal scroller. It has to be set here: `listRowInsets` on the section loses to
    /// the insets this puts on its rows.
    init(_ title: String? = nil, edgeToEdge: Bool = false, @ViewBuilder content: () -> Content,
         @ViewBuilder footer: () -> Footer) {
        self.title = title
        self.edgeToEdge = edgeToEdge
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        Section {
            content.notebookRowEdges(inset: !edgeToEdge)
        } header: {
            if let title { NotebookSectionLabel(title).notebookListHeader() }
        } footer: {
            footer
                .font(.dm(12, relativeTo: .caption))
                .foregroundStyle(Notebook.muted)
                .listRowInsets(EdgeInsets(top: 8, leading: Notebook.margin,
                                          bottom: 8, trailing: Notebook.margin))
        }
        .listRowBackground(Notebook.surface)
        .listRowSeparatorTint(Notebook.hairline)
    }
}

extension NotebookSection where Footer == EmptyView {
    init(_ title: String? = nil, edgeToEdge: Bool = false,
         @ViewBuilder content: () -> Content) {
        self.init(title, edgeToEdge: edgeToEdge, content: content, footer: { EmptyView() })
    }
}

extension View {
    /// A list section header on the page colour, so rows scrolling under it stay readable.
    func notebookListHeader() -> some View {
        self
            .padding(.top, 14)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRowInsets(EdgeInsets(top: 0, leading: Notebook.margin,
                                      bottom: 0, trailing: Notebook.margin))
            .background(Notebook.surface)
    }

    /// Lines rows and their hairlines up with the page margin. Without it a hairline starts at the
    /// row's first text, so rows with icons and rows without don't match.
    func notebookRowEdges(inset: Bool = true) -> some View {
        self
            .listRowInsets(inset ? EdgeInsets(top: 8, leading: Notebook.margin,
                                              bottom: 8, trailing: Notebook.margin)
                                 : EdgeInsets())
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// Styles a `List`, or a screen containing one, as a flat page. Use `List` rather than
    /// `Form`, which keeps its grouped boxes.
    func notebookList() -> some View {
        self
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .font(.dm(16))
            .background(Notebook.surface)
            .tint(Notebook.accentInk)
    }

    /// `notebookList()` for the root of a sheet that keeps its navigation bar.
    func notebookSheet() -> some View {
        notebookList().presentationDragIndicator(.visible)
    }

    /// A selectable capsule: yellow when active, outlined otherwise.
    func notebookChip(active: Bool) -> some View {
        self
            .font(.dm(13, active ? .bold : .medium, relativeTo: .footnote))
            .foregroundStyle(active ? Notebook.onAccent : Notebook.text)
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(Capsule().fill(active ? Notebook.accent : Notebook.surface))
            .overlay(Capsule().strokeBorder(Notebook.line, lineWidth: Notebook.lineWidth))
    }
}

// MARK: - System controls

/// DM Sans and the accent on the UIKit-backed controls SwiftUI can't style directly.
enum NotebookAppearance {
    @MainActor static func apply() {
        func font(_ size: CGFloat, _ weight: DMSans.Weight) -> UIFont {
            (DMSans.isAvailable ? UIFont(name: weight.rawValue, size: size) : nil)
                ?? .systemFont(ofSize: size, weight: weight == .bold ? .bold : .medium)
        }
        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: font(17, .bold)]
        bar.largeTitleTextAttributes = [.font: font(28, .bold)]

        UITabBarItem.appearance().setTitleTextAttributes([.font: font(10, .medium)], for: .normal)

        let segments = UISegmentedControl.appearance()
        segments.selectedSegmentTintColor = UIColor(Notebook.accent)
        segments.setTitleTextAttributes([.font: font(13, .medium),
                                         .foregroundColor: UIColor(Notebook.text)], for: .normal)
        segments.setTitleTextAttributes([.font: font(13, .bold),
                                         .foregroundColor: UIColor(Notebook.onAccent)], for: .selected)
    }
}
