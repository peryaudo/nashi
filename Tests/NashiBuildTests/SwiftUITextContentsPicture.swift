// SPDX-License-Identifier: Apache-2.0
// Texts with formatted values, a date, attributed parts, Markdown and a sum in the picture of a
// session (docs/spec/SwiftUI/TextContents.md).
import SwiftUI

private func marked(_ string: String, _ change: (inout AttributedString) -> Void) -> AttributedString {
    var result = AttributedString(string)
    change(&result)
    return result
}

private struct Root: View {
    var body: some View {
        let red = Color(.sRGB, red: 1, green: 0, blue: 0, opacity: 1)
        let green = Color(.sRGB, red: 0, green: 1, blue: 0, opacity: 1)
        let blue = Color(.sRGB, red: 0, green: 0, blue: 1, opacity: 1)
        var filled = marked("ab") { $0.kern = 2 }
        filled.append(marked("      ") { $0.backgroundColor = red })
        filled.append(marked("cd") { $0.baselineOffset = 4 })
        // Each text stands at the top left of a slot of its own, 80 points high, from the second slot on.
        func slot(_ text: Text) -> some View {
            text.frame(width: 402, height: 80, alignment: .topLeading)
        }
        return VStack(spacing: 0) {
            Color.white.frame(width: 402, height: 80)
            slot(Text(1234567, format: .number))
            slot(Text(Date(timeIntervalSince1970: 1_700_000_000), style: .date))
            slot(Text(filled))
            slot(Text(marked("mmmm mm") { $0.underlineStyle = Text.LineStyle(color: green) }))
            slot(Text(marked("mmmm mm") { $0.strikethroughStyle = Text.LineStyle(color: blue) }))
            slot(Text(verbatim: "ab ") + Text(verbatim: "cd").foregroundColor(red))
            slot(Text("**bold** [link](https://example.com)"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .font(.system(size: 40))
        .environment(\.locale, Locale(identifier: "en_US"))
    }
}

@main private struct TextContentsPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
