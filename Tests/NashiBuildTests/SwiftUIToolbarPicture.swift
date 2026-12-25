// SPDX-License-Identifier: Apache-2.0
// The parts of toolbars in the picture of a session, and what a tap on them reaches
// (docs/spec/SwiftUI/Toolbars.md).
import Foundation
import SwiftUI
import UIKit

// Unbuffered, so that the test reads it while the app runs.
private func report(_ name: String) {
    let line = Array("ran \(name)\n".utf8)
    _ = write(STDERR_FILENO, line, line.count)
}

private struct Root: View {
    @State private var plain = false

    var body: some View {
        NavigationStack {
            Color.white
            .navigationTitle("Heading")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(action: { report("cancel") }) { Text("Cancel") } }
                ToolbarItem(placement: .principal) { Button(action: { report("middle") }) { Text("Middle") } }
                ToolbarItem(placement: .confirmationAction) { Button(action: { report("done") }) { Text("Done") } }
                ToolbarItem(placement: .secondaryAction) { Button(action: { report("unseen") }) { Text("Unseen") } }
                ToolbarItemGroup(placement: .bottomBar) {
                    Button(action: { report("left") }) { Text("Left") }
                    Spacer()
                    Button(action: { report("off") }) { Text("Off") }.disabled(true)
                    Spacer()
                    Button(action: { report("switch"); plain.toggle() }) { Text("Switch") }
                }
                // Shown above a keyboard alone, so no part of the picture.
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(action: {}) { Text("Return") }
                }
            }
            .toolbar(plain ? .hidden : .visible, for: .navigationBar)
        }
    }
}

private struct Banner: View {
    var body: some View {
        NavigationStack {
            Color.white
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { Button(action: {}) { Text("Item") } }
                .toolbarBackground(Color(.sRGB, red: 0, green: 0.25, blue: 0.75), for: .navigationBar)
                .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

// A bottom toolbar outside every stack.
private struct Lone: View {
    var hiddenInside = false

    var body: some View {
        Color.white
            .toolbar(hiddenInside ? .hidden : .automatic, for: .bottomBar)
            .toolbar {
                ToolbarItem(placement: .bottomBar) { Button(action: { report("solo") }) { Text("Solo") } }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button(action: {}) { Text("Return") }
                }
            }
    }
}

// What a tab's content asks of the navigation bar around its tab view.
private struct Tabbed: View {
    var body: some View {
        NavigationStack {
            TabView {
                Tab("One", systemImage: "star") {
                    Color.white
                        .toolbarBackground(Color(.sRGB, red: 0, green: 0.25, blue: 0.75), for: .navigationBar)
                        .toolbarBackground(.visible, for: .navigationBar)
                }
            }
            .navigationTitle("Heading")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// A field that keeps its status unless it is made to give it up.
private final class HeldField: UITextField {
    override func resignFirstResponder() -> Bool { false }
}

// A list under a hidden navigation bar, where a title has nowhere to show.
private struct HiddenList: View {
    let title: String

    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .navigationTitle(title)
                .toolbar(.hidden, for: .navigationBar)
        }
    }
}

// A button that brings the keyboard up, beside a keyboard item the target cannot show.
private struct Typing: View {
    let stacked: Bool

    private var content: some View {
        Color.white
            .toolbar {
                ToolbarItem(placement: .bottomBar) { Button(action: { type() }) { Text("Type") } }
                ToolbarItem(placement: .keyboard) { Button(action: {}) { Text("Return") } }
            }
    }

    var body: some View {
        if stacked { NavigationStack { content } } else { content }
    }

    private func type() {
        let window = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?.windows.first
        let field = HeldField(frame: CGRect(x: 100, y: 200, width: 200, height: 34))
        window?.addSubview(field)
        _ = field.becomeFirstResponder()
        let asked = window?.endEditing(false) == true
        let held = field.isFirstResponder
        let forced = window?.endEditing(true) == true
        report("ended \(asked) \(held) \(forced) \(field.isFirstResponder)")
        report(field.becomeFirstResponder() ? "type" : "no keyboard")
    }
}

@main private struct ToolbarPictureApp: App {
    var body: some Scene {
        WindowGroup {
            switch ProcessInfo.processInfo.environment["NASHI_TOOLBAR_SCREEN"] {
            case "banner": Banner()
            case "lone": Lone()
            case "lone-hidden-inside": Lone(hiddenInside: true)
            case "lone-hidden-around": Lone().toolbar(.hidden, for: .bottomBar)
            case "tabbed": Tabbed()
            case "hidden-list": HiddenList(title: "Settings")
            case "hidden-list-untitled": HiddenList(title: "")
            case "typing": Typing(stacked: false)
            case "typing-stacked": Typing(stacked: true)
            default: Root()
            }
        }
    }
}
