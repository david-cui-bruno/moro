import SwiftUI

enum MoroTheme {
    static let paper = Color(red: 243/255, green: 236/255, blue: 221/255)
    static let ink = Color(red: 30/255, green: 26/255, blue: 23/255)
    static let red = Color(red: 168/255, green: 34/255, blue: 27/255)
    static let muted = Color(red: 106/255, green: 98/255, blue: 88/255)
    static func title(_ size: CGFloat = 30) -> Font {
        .custom("YoungSerif-Regular", size: size, relativeTo: .title)
    }
}
