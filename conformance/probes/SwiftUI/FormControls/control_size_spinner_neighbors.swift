// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var advance: ((ControlSize) -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

private let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small), ("regular", .regular),
                                              ("large", .large), ("extraLarge", .extraLarge)]
private let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, journal: Journal,
                              use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func box(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ frames: [String: CGRect]) {
    let values = frames.mapValues(box)
    if values.isEmpty { r.record(key, values) } else { r.record(key, values, as: .geometry) }
}

// The place of an indicator beside a text, and between colors and a text with default spacing.
// The width of the text follows the system face, so only places that do not depend on it are kept.
@MainActor
func probe_SwiftUI_FormControls_control_size_spinner_neighbors(_ r: Recorder) {
    for (styleName, style) in styles {
        let rows = Journal()
        let beside = VStack(spacing: 20) {
            ForEach(sizes.indices, id: \.self) { index in
                let name = sizes[index].0
                HStack {
                    ProgressView().measured(name + "Spinner")
                    Text("Loading").measured(name + "Text")
                }.measured(name + "Stack").controlSize(sizes[index].1)
            }
        }
        present(beside, style: style, journal: rows) { _ in
            for (sizeName, _) in sizes {
                let key = styleName + "_" + sizeName
                guard let spinner = rows.frames[sizeName + "Spinner"], let text = rows.frames[sizeName + "Text"],
                      let stack = rows.frames[sizeName + "Stack"] else {
                    r.record(key + "RowMissing", true)
                    continue
                }
                r.record(key + "Row", [Double(spinner.minX - stack.minX), Double(spinner.minY - stack.minY),
                                       Double(spinner.width), Double(spinner.height),
                                       Double(text.minX - spinner.maxX), Double(text.minY - stack.minY),
                                       Double(text.height), Double(stack.height),
                                       Double(stack.maxX - text.maxX)], as: .geometry)
            }
        }
        let columns = Journal()
        let between = VStack(spacing: 20) {
            ForEach(sizes.indices, id: \.self) { index in
                let name = sizes[index].0
                VStack {
                    Color.red.frame(height: 10).measured(name + "Above")
                    ProgressView().measured(name + "Spinner")
                    Text("Loading").measured(name + "Text")
                    Color.blue.frame(height: 10).measured(name + "Below")
                }.measured(name + "Stack").controlSize(sizes[index].1)
            }
        }
        present(between, style: style, journal: columns) { _ in
            for (sizeName, _) in sizes {
                let key = styleName + "_" + sizeName
                let f = columns.frames
                guard let spinner = f[sizeName + "Spinner"], let text = f[sizeName + "Text"],
                      let above = f[sizeName + "Above"], let below = f[sizeName + "Below"],
                      let stack = f[sizeName + "Stack"] else {
                    r.record(key + "ColumnMissing", true)
                    continue
                }
                r.record(key + "Column", [box(above), box(spinner), box(below), box(stack)], as: .geometry)
                r.record(key + "ColumnText", [Double(text.minY), Double(text.height)], as: .geometry)
            }
        }
    }
}
