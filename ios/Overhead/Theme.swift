import CoreText
import SwiftUI
import UIKit

/// The look of wesklein.com: IBM Plex Sans (Medium for titles, never bold)
/// and Plex Mono for small labels, #111 on white or #e8e8e8 on #1a1a1a, no
/// accent colour and plain medium-weight text actions. Lists sit on rounded
/// cards a shade off the page. iOS's own prompts and the keyboard keep the
/// system look.
enum Theme {
    static let background = dynamic(light: 0xFFFFFF, dark: 0x1A1A1A)
    static let text = dynamic(light: 0x111111, dark: 0xE8E8E8)
    static let secondary = dynamic(light: 0x666666, dark: 0x999999)
    /// List cards: a shade off the page.
    static let surface = dynamic(light: 0xF4F4F4, dark: 0x242424)

    /// PostScript names of the bundled fonts (Fonts/, SIL Open Font License).
    static let sans = "IBMPlexSans"
    static let sansMedium = "IBMPlexSans-Medm"
    static let mono = "IBMPlexMono"

    /// How far the text inside an inset-grouped card sits in from the card's
    /// edge (the bar's own margin): the large title is moved in by this.
    static let largeTitleIndent: CGFloat = 15

    /// Registers the fonts and styles the UIKit bars SwiftUI draws with.
    /// Call once, before the first view appears.
    static func install() {
        for file in ["IBMPlexSans-Regular", "IBMPlexSans-Medium", "IBMPlexMono-Regular"] {
            if let url = Bundle.main.url(forResource: file, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }

        let plain = UIBarButtonItemAppearance()
        plain.normal.titleTextAttributes = [.font: uiFont(sans, 17, .body)]
        let strong = UIBarButtonItemAppearance()
        strong.normal.titleTextAttributes = [.font: uiFont(sansMedium, 17, .body)]

        // Transparent in both states: when the large title collapses, the
        // inline title sits on the page with iOS's soft scroll-edge fade
        // instead of on a solid block.
        let bar = UINavigationBarAppearance()
        bar.configureWithTransparentBackground()
        bar.titleTextAttributes = [.font: uiFont(sansMedium, 17, .headline), .foregroundColor: text]
        // The large title starts where the text inside the cards does (the
        // "Nearby" label, row text), not at the cards' outer edge: the bar
        // puts it at the 16 pt margin, so indent it by the cards' own inset.
        let indent = NSMutableParagraphStyle()
        indent.firstLineHeadIndent = largeTitleIndent
        indent.headIndent = largeTitleIndent
        bar.largeTitleTextAttributes = [
            .font: uiFont(sansMedium, 28, .largeTitle), .foregroundColor: text, .paragraphStyle: indent,
        ]
        bar.buttonAppearance = plain
        bar.backButtonAppearance = plain
        bar.doneButtonAppearance = strong
        UINavigationBar.appearance().standardAppearance = bar
        UINavigationBar.appearance().scrollEdgeAppearance = bar
        UINavigationBar.appearance().compactAppearance = bar
    }

    private static func uiFont(_ name: String, _ size: CGFloat, _ style: UIFont.TextStyle) -> UIFont {
        let base = UIFont(name: name, size: size) ?? .systemFont(ofSize: size)
        return UIFontMetrics(forTextStyle: style).scaledFont(for: base)
    }

    private static func dynamic(light: UInt32, dark: UInt32) -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? rgb(dark) : rgb(light) }
    }

    private static func rgb(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1)
    }
}

extension Color {
    static let pageBackground = Color(uiColor: Theme.background)
    static let pageText = Color(uiColor: Theme.text)
    static let pageSecondary = Color(uiColor: Theme.secondary)
    static let pageSurface = Color(uiColor: Theme.surface)
}

extension Font {
    /// Plex Sans at the size for `style`; it follows Dynamic Type.
    static func plex(_ style: Font.TextStyle, medium: Bool = false) -> Font {
        .custom(medium ? Theme.sansMedium : Theme.sans, size: size(style), relativeTo: style)
    }

    /// Plex Mono, for section labels.
    static func plexMono(_ style: Font.TextStyle) -> Font {
        .custom(Theme.mono, size: size(style), relativeTo: style)
    }

    private static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 28
        case .title: 24
        case .title2: 22
        case .title3: 19
        case .headline, .body, .callout: 16
        case .subheadline: 14
        case .footnote: 13
        case .caption, .caption2: 12
        @unknown default: 16
        }
    }
}

extension View {
    /// The app-wide look: Plex, page colours, no accent colour.
    func themed() -> some View {
        font(.plex(.body))
            .foregroundStyle(Color.pageText)
            .tint(Color.pageText)
    }

    /// A List or Form drawn on the page background instead of grey.
    func pageList() -> some View {
        scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            .background(Color.pageBackground)
            .softTopEdge()
    }

    /// Rows on a card in the surface colour, with faint dividers.
    func cardRows() -> some View {
        listRowBackground(Color.pageSurface).listRowSeparatorTint(Color.pageText.opacity(0.12))
    }

    /// Rows straight on the page: no card or separators (the Save button).
    func plainRows() -> some View {
        listRowBackground(Color.clear).listRowSeparator(.hidden)
    }

    func pageSheet() -> some View {
        presentationBackground(Color.pageBackground)
    }
}

/// A section header in the site's mono label style.
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.plexMono(.caption)).textCase(nil).foregroundStyle(Color.pageSecondary)
    }
}

/// The one solid button on a screen: text colour fill, rounded 8.
struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Styled(configuration: configuration)
    }

    private struct Styled: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label
                .font(.plex(.body, medium: true))
                .foregroundStyle(Color.pageBackground)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Color.pageText.opacity(enabled ? 1 : 0.25), in: RoundedRectangle(cornerRadius: 8))
                .opacity(configuration.isPressed ? 0.6 : 1)
        }
    }
}

/// Secondary actions: plain text buttons in the text colour, medium weight
/// so they read as tappable (the iOS convention, without an accent colour).
struct TextLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Styled(configuration: configuration)
    }

    private struct Styled: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label
                .font(.plex(.body, medium: true))
                .foregroundStyle(enabled ? Color.pageText : Color.pageSecondary)
                .opacity(configuration.isPressed ? 0.5 : 1)
        }
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == TextLinkButtonStyle {
    static var textLink: TextLinkButtonStyle { TextLinkButtonStyle() }
}

private extension View {
    /// iOS 26+: content fades under the bar instead of behind a hard band.
    @ViewBuilder func softTopEdge() -> some View {
        if #available(iOS 26, *) {
            scrollEdgeEffectStyle(.soft, for: .top)
        } else {
            self
        }
    }
}
