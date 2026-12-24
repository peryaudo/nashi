// SPDX-License-Identifier: Apache-2.0
// One text of each content that docs/spec/SwiftUI/TextContents.md covers, for the labels an
// accessibility client reads (U35 to U37).
import Foundation
import SwiftUI

private func marked(_ string: String, _ change: (inout AttributedString) -> Void) -> AttributedString {
    var result = AttributedString(string)
    change(&result)
    return result
}

private struct Page: View {
    private let fixed = Date(timeIntervalSince1970: 1_700_000_000)
    private let ahead = Date().addingTimeInterval(8620.5)

    var body: some View {
        var styled = marked("big ") { $0.font = .largeTitle }
        styled.append(marked("under ") { $0.underlineStyle = Text.LineStyle.single })
        styled.append(marked("link") { $0.link = URL(string: "https://example.com/a")! })
        return VStack(spacing: 4) {
            Text(1234567.5, format: .number)
            Text(0.42, format: .percent)
            Text(fixed, style: .date)
            Text(fixed, style: .time)
            Text(ahead, style: .relative)
            Text(ahead, style: .offset)
            Text(ahead, style: .timer)
            Text(styled)
            Text("**bold** _slanted_ ~~struck~~ `code` [mill](https://example.com)")
            Text("go https://example.com/mm")
            Text("![Wave](https://example.com/i.png) image")
            Text(verbatim: "sum ") + Text(verbatim: "of parts").bold()
            Text("in \(Text(verbatim: "side").italic()) and \(fixed, style: .date)")
        }
        .environment(\.locale, Locale(identifier: "en_US"))
    }
}

@main
struct TextContentsApp: App {
    var body: some Scene {
        WindowGroup {
            Page()
        }
    }
}
