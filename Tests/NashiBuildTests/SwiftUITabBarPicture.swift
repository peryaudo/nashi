// SPDX-License-Identifier: Apache-2.0
// The tab bar in the picture of a session: titles, badge, plate and shadow (docs/spec/SwiftUI/TabView.md).
import SwiftUI

private struct Root: View {
    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") { Color.white }
            Tab("Search", systemImage: "magnifyingglass") { Color.white }
            Tab("Saved", systemImage: "bookmark") { Color.white }.badge(3)
            Tab("Profile", systemImage: "person") { Color.white }
        }
    }
}

@main private struct TabBarPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
