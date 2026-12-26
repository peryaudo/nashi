// SPDX-License-Identifier: Apache-2.0
// A tint around a tab view of three tabs, one of which has a tint of its own, read in the picture
// of a session (docs/spec/SwiftUI/TabView.md).
import SwiftUI

private struct Page: View {
    var body: some View {
        VStack {
            Button("Press") {}
            Rectangle().fill(.tint).frame(width: 100, height: 50)
        }
    }
}

private struct Root: View {
    var body: some View {
        TabView {
            Tab("One", systemImage: "star") { Page() }
            Tab("Two", systemImage: "gear") { Page().tint(Color(red: 0.1, green: 0.6, blue: 0.2)) }
            Tab("Three", systemImage: "house") { Page() }
        }
        .tint(Color(red: 0.8, green: 0.2, blue: 0.5))
    }
}

@main private struct TabTintApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
