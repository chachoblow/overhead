import CoreText
import SwiftUI
import UIKit

/// The look of wesklein.com: IBM Plex Sans (Medium for titles, never bold)
/// and Plex Mono for small labels, #111 on white or #e8e8e8 on #1a1a1a, no
/// accent colour, underlined text actions and no cards. iOS's own prompts
/// and the keyboard keep the system look.
enum Theme {
    static let background = dynamic(light: 0xFFFFFF, dark: 0x1A1A1A)
    static let text = dynamic(light: 0x111111, dark: 0xE8E8E8)
    static let secondary = dynamic(light: 0x666666, dark: 0x999999)

    /// PostScript names of the bundled fonts (Fonts/, SIL Open Font License).
    static let sans = "IBMPlexSans"
    static let sansMedium = "IBMPlexSans-Medm"
    static let mono = "IBMPlexMono"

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

        let bar = UINavigationBarAppearance()
        bar.configureWithOpaqueBackground()
        bar.backgroundColor = background
        bar.shadowColor = .clear
        bar.titleTextAttributes = [.font: uiFont(sansMedium, 17, .headline), .foregroundColor: text]
        bar.largeTitleTextAttributes = [.font: uiFont(sansMedium, 28, .largeTitle), .foregroundColor: text]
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
        scrollContentBackground(.hidden).background(Color.pageBackground)
    }

    /// Rows without the white card or separators.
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

/// Secondary actions: underlined text, like the site's links.
struct UnderlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Styled(configuration: configuration)
    }

    private struct Styled: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label
                .font(.plex(.body, medium: true))
                .underline()
                .foregroundStyle(enabled ? Color.pageText : Color.pageSecondary)
                .opacity(configuration.isPressed ? 0.5 : 1)
        }
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

extension ButtonStyle where Self == UnderlineButtonStyle {
    static var underlined: UnderlineButtonStyle { UnderlineButtonStyle() }
}
