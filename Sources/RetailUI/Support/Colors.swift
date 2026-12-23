import SwiftUI

extension Color {
    /// The quiet gray of ``SwiftUICore/View/photoTile(alignment:cornerRadius:artwork:)``, in light and dark mode.
    public static let photoTile = Color(light: Color(white: 0.95), dark: Color(white: 0.13))

    static let canvas = Color(
        light: Color(red: 254 / 255, green: 1, blue: 1),
        dark: Color(red: 16 / 255, green: 16 / 255, blue: 16 / 255)
    )

    static let inactiveFill = Color(
        light: Color(red: 229 / 255, green: 229 / 255, blue: 234 / 255),
        dark: Color(red: 44 / 255, green: 44 / 255, blue: 46 / 255)
    )

    static let raised = Color(
        light: .white,
        dark: Color(red: 44 / 255, green: 44 / 255, blue: 46 / 255)
    )

    /// `primary` as a plain color. Liquid Glass fades a fill in `Color.primary`.
    static let ink = Color(light: .black, dark: .white)

    static let inverse = Color(light: .white, dark: .black)

    private init(light: Color, dark: Color) {
        #if canImport(UIKit)
        let lightColor = UIColor(light)
        let darkColor = UIColor(dark)
        self.init(uiColor: UIColor { $0.userInterfaceStyle == .dark ? darkColor : lightColor })
        #else
        let lightColor = NSColor(light)
        let darkColor = NSColor(dark)
        self.init(nsColor: NSColor(name: nil) {
            $0.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? darkColor : lightColor
        })
        #endif
    }
}
