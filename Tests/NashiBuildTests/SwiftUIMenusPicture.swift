// SPDX-License-Identifier: Apache-2.0
// Menus and context menus in a session (docs/spec/SwiftUI/Menus.md, "Choices on the target").
import Foundation
import SwiftUI
import UIKit

private func log(_ line: String) {
    print(line)
    fflush(nil)
}

private extension View {
    /// Logs where a view stands: its name and its frame in the window.
    func placed(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onAppear {
                    let frame = proxy.frame(in: .global)
                    log("frame \(name) \(frame.minX) \(frame.minY) \(frame.width) \(frame.height)")
                }
            }
        }
    }
}

private struct Extra: View {
    var body: some View { Button("Custom") { log("custom") } }
}

private struct Root: View {
    var body: some View {
        VStack(spacing: 24) {
            Menu("Actions") {
                Button("First") { log("first") }
                Button("Delete", role: .destructive) { log("delete") }
                Section("Group") {
                    Button("Star", systemImage: "star") { log("star") }
                    Button("Off") { log("off") }.disabled(true)
                }
                Menu("More") {
                    Button("Deep") { log("deep") }
                    Extra()
                }
            }.placed("Actions")
            Menu("Primary") { Button("Second") { log("second") } } primaryAction: { log("primary") }.placed("Primary")
            Text("Hold me").contextMenu { Button("Copy") { log("copy") } }.placed("Hold")
            Button("Tappable") { log("tappable") }
                .contextMenu { Button("Other") { log("other") } } preview: {
                    Color(red: 0, green: 1, blue: 0).frame(width: 100, height: 60)
                }.placed("Tappable")
            Text("Empty").contextMenu {}.placed("Empty")
        }
    }
}

@main private struct MenusPictureApp: App {
    var body: some Scene { WindowGroup { Root() } }
}
