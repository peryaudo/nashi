// SPDX-License-Identifier: Apache-2.0
// A colored line across an edge of the safe area in scrolled content. Arguments: the container, the height
// before the line, how the screen is scrolled, the line's height or 0 for the text's own, and whether the
// rows after it are colored or clear.
// SwiftUI/OverlaysAndBackgrounds memo, S4.
import SwiftUI

private let tone = Color(red: 0.94, green: 0.94, blue: 0.97)
private let next = Color(red: 0.8, green: 0.1, blue: 0.1)

private func filler(_ height: CGFloat) -> some View { Color.clear.frame(height: height) }

private struct Screen: View {
    let kind: String
    let lead: CGFloat
    let scrolls: Bool
    let height: CGFloat
    let colored: Bool

    @ViewBuilder private var line: some View {
        if height > 0 {
            Text("Coffees").frame(maxWidth: .infinity, alignment: .leading).frame(height: height).background(tone)
        } else {
            Text("Coffees").frame(maxWidth: .infinity, alignment: .leading).background(tone)
        }
    }

    // With `scrolls`, the mark comes to the top of the safe area, `lead` above the line.
    @ViewBuilder private var before: some View {
        if scrolls {
            filler(300)
            filler(20).id("mark")
            filler(lead - 20)
        } else {
            filler(lead)
        }
    }

    private var after: some View {
        VStack(spacing: 0) {
            if colored { Color.clear.frame(height: 30).background(next) } else { filler(30) }
            filler(900)
        }
    }

    var body: some View {
        ScrollViewReader { reader in
            content.onAppear { if scrolls { reader.scrollTo("mark", anchor: .top) } }
        }
    }

    @ViewBuilder private var content: some View {
        switch kind {
        case "pinned", "unpinned":
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: kind == "pinned" ? [.sectionHeaders] : []) {
                    before
                    Section { after } header: { line }
                }
            }
        case "row":
            ScrollView { LazyVStack(spacing: 0) { before; line; after } }
        case "plain":
            ScrollView { VStack(spacing: 0) { before; line; after } }
        default:
            List {
                filler(lead).listRowInsets(EdgeInsets()).listRowSeparator(.hidden)
                line.listRowInsets(EdgeInsets()).listRowSeparator(.hidden)
            }.listStyle(.plain)
        }
    }
}

@main struct ScrolledBackgrounds: App {
    var body: some Scene {
        WindowGroup {
            let arguments = CommandLine.arguments
            Screen(kind: arguments[1], lead: CGFloat(Double(arguments[2])!), scrolls: arguments[3] == "scrollTo",
                   height: CGFloat(Double(arguments[4])!), colored: arguments[5] == "colored")
        }
    }
}
