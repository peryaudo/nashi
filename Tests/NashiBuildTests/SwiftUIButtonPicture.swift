// SPDX-License-Identifier: Apache-2.0
// The buttons in the picture of a session, at rest and under a finger (docs/spec/SwiftUI/Buttons.md).
import Foundation
import SwiftUI
import UIKit

private func log(_ line: String) {
    print(line)
    fflush(nil)
}

private extension View {
    /// Logs where a button stands: its name and its frame in the window.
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

private struct Pressing: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(20)
            .background(configuration.isPressed ? Color(red: 1, green: 0, blue: 0) : Color(red: 0, green: 1, blue: 0))
    }
}

/// A style that reads the environment and keeps state of its own.
private struct Reading: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    @State private var appeared = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(!isEnabled ? Color(red: 1, green: 0, blue: 0)
                : appeared ? Color(red: 0, green: 0, blue: 1) : Color(red: 0, green: 1, blue: 0))
            .onAppear { appeared = true }
    }
}

private func template() -> UIImage {
    UIGraphicsImageRenderer(size: CGSize(width: 40, height: 20)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 40, height: 20))
    }.withRenderingMode(.alwaysTemplate)
}

private struct Root: View {
    var body: some View {
        NavigationStack {
            buttons.toolbar {
                ToolbarItem {
                    HStack(spacing: 2) {
                        Button("Add", systemImage: "plus") {}.buttonStyle(.borderedProminent).placed("BarSymbol")
                        Button("Add", systemImage: "plus") {}.buttonStyle(.borderedProminent)
                            .tint(Color(red: 0, green: 0.5, blue: 0)).placed("BarSymbolTinted")
                        Button("Drop", systemImage: "trash", role: .destructive) {}.buttonStyle(.bordered).placed("BarSymbolDrop")
                        Button(role: .destructive, action: {}) { Image(uiImage: template()) }.placed("BarTemplate")
                        Button("Save") {}.buttonStyle(.borderedProminent).placed("Bar")
                        Button("Tinted") {}.tint(Color(red: 1, green: 0, blue: 0)).placed("BarTinted")
                    }
                }
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button(action: {}) { Color.clear.frame(width: 40, height: 20) }.buttonStyle(Reading()).placed("Reading")
            Button(action: {}) { Color.clear.frame(width: 40, height: 20) }.buttonStyle(Reading()).disabled(true).placed("Off")
            Button("Automatic") { log("automatic") }.placed("Automatic")
            Button("Plain") { log("plain") }.buttonStyle(.plain).placed("Plain")
            Button("Bordered") { log("bordered") }.buttonStyle(.bordered).placed("Bordered")
            Button("Prominent") { log("prominent") }.buttonStyle(.borderedProminent).placed("Prominent")
            Button("Delete", role: .destructive) { log("delete") }.buttonStyle(.bordered).placed("Delete")
            Button("Disabled") { log("disabled") }.buttonStyle(.borderedProminent).disabled(true).placed("Disabled")
            Button(action: { log("picture") }) { Image(uiImage: template()) }.buttonStyle(.borderedProminent).placed("Picture")
            Button(action: { log("custom") }) { Text("Custom") }.buttonStyle(Pressing()).placed("Custom")
            Button("Remove", systemImage: "trash") { log("remove") }.buttonStyle(.borderedProminent).placed("Symbol")
            Button("Keep", systemImage: "folder", role: .destructive) { log("keep") }.buttonStyle(.bordered).disabled(true).placed("SymbolOff")
            Button(LocalizedStringResource("Round"), systemImage: "trash") {}.buttonStyle(.borderedProminent).buttonBorderShape(.circle).placed("Round")
            Button(action: {}) { Rectangle().frame(width: 40, height: 20) }.buttonStyle(.bordered).disabled(true)
                .foregroundStyle(Color(red: 0, green: 0, blue: 0)).placed("Faded")
        }
    }
}

@main private struct ButtonPictureApp: App {
    var body: some Scene {
        WindowGroup { Root() }
    }
}
