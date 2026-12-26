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
                Button {} label: {
                    Text("Share")
                    Text("With others")
                }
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
                        .contentShape(.contextMenuPreview, RoundedRectangle(cornerRadius: 30))
                }.placed("Tappable")
            Text("Empty").contextMenu {}.placed("Empty")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .bottomLeading) {
            Button("Out") { log("out") }.placed("Out")
        }
    }
}

/// A view with a context menu that is taller than a preview may be.
private struct Tall: View {
    var body: some View {
        Color(red: 0, green: 0, blue: 1).frame(width: 300, height: 760)
            .contextMenu { Button("Tall item") { log("tall") } }
    }
}

/// Two menus near the bottom, which open above their sources: one in a list, one in none.
private struct Low: View {
    let inList: Bool

    var menu: some View {
        Menu("Low") {
            Button("One") {}
            Button("Two") {}
        }.placed("Low")
    }

    var body: some View {
        if inList {
            List {
                ForEach(0..<13, id: \.self) { Text("Row \($0)") }
                menu
            }
        } else {
            VStack {
                Spacer()
                menu
            }
        }
    }
}

/// A scroll view with a context menu at its top and a menu near the bottom of the screen.
private struct Scrolled: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Color(red: 1, green: 1, blue: 0).frame(height: 200)
                    .contextMenu { Button("Held") { log("held") } }.placed("Yellow")
                Color.white.frame(height: 480)
                Menu("Low") {
                    Button("One") { log("one") }
                    Button("Two") {}
                }.placed("Low")
                Color.white.frame(height: 900)
            }
        }
    }
}

private struct Dragged: View {
    var body: some View {
        Color.white.sheet(isPresented: .constant(true)) {
            Color(red: 1, green: 1, blue: 0).contextMenu { Button("Held") {} }
                .placed("Sheet")
        }
    }
}

@main private struct MenusPictureApp: App {
    var body: some Scene {
        WindowGroup {
            switch CommandLine.arguments.dropFirst().first {
            case "tall": Tall()
            case "list": Low(inList: true)
            case "low": Low(inList: false)
            case "sheet": Dragged()
            case "scroll": Scrolled()
            default: Root()
            }
        }
    }
}
