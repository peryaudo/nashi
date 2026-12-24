// SPDX-License-Identifier: Apache-2.0
// A tab view and a navigation stack in one of its tabs, tapped and read in a session
// (docs/spec/SwiftUI/TabView.md).
import Glibc
import SwiftUI

private func log(_ line: String) {
    print("tab \(line)")
    fflush(nil)
}

private struct Root: View {
    @State private var selection = 1

    var body: some View {
        TabView(selection: Binding(get: { selection }, set: { log("write \($0)"); selection = $0 })) {
            Tab("One", systemImage: "star", value: 1) {
                NavigationStack {
                    Text("First").navigationTitle("Harbour").onAppear { log("appear one") }.onDisappear { log("disappear one") }
                }
            }
            Tab("Two", systemImage: "gear", value: 2) {
                Text("Second").onAppear { log("appear two") }.onDisappear { log("disappear two") }
            }
            .badge(3)
        }
    }
}

@main private struct TabViewApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
