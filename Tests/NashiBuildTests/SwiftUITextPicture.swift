// SPDX-License-Identifier: Apache-2.0
// Lines of text, underlines and strikethroughs in the picture of a session
// (docs/spec/SwiftUI/TextModifiers.md).
import SwiftUI

// Each text stands at the top left of a row of this height, so that the test knows its place. The
// first row keeps clear of the status bar over it.
private struct Row<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View { content.frame(width: 400, height: 120, alignment: .topLeading) }
}

private struct Root: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Row {
                HStack(spacing: 20) {
                    Text(verbatim: "MM      ").underline(color: .red).background(Color(red: 1, green: 1, blue: 0))
                    Text(verbatim: "AVAVAV").kerning(4).background(Color(red: 1, green: 1, blue: 0))
                }
                .padding(.top, 60)
            }
            Row { Text(verbatim: "Underlined").underline(color: .red) }
            Row { Text(verbatim: "Struck out").strikethrough(color: .blue) }
            Row { Text(verbatim: "one\ntwo\nthree").lineLimit(2).lineSpacing(20) }
            Row { Text(verbatim: "MM\nMMMMMM").underline(color: .red).multilineTextAlignment(.trailing) }
            Row { Text(verbatim: "abcdefghijklmnopqrstuvwxyz").lineLimit(1).frame(width: 150, alignment: .leading) }
            Row {
                Text(verbatim: "shrunk to half its size").lineLimit(1).minimumScaleFactor(0.25)
                    .frame(width: 150, alignment: .leading)
            }
        }
        .font(.system(size: 40))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
    }
}

@main private struct TextPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
