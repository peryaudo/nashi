// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }

    @ViewBuilder func styled(_ style: String) -> some View {
        switch style {
        case "bordered": buttonStyle(.bordered)
        case "prominent": buttonStyle(.borderedProminent)
        case "borderless": buttonStyle(.borderless)
        case "plain": buttonStyle(.plain)
        default: self
        }
    }
}

private let title = "Handgloves Waffle 0123"

@MainActor
private func candidates() -> [(String, Font)] {
    [("body", .body), ("subheadline", .subheadline), ("callout", .callout), ("footnote", .footnote),
     ("bodyMedium", Font.body.weight(.medium)), ("bodySemibold", Font.body.weight(.semibold)),
     ("subheadlineMedium", Font.subheadline.weight(.medium)), ("subheadlineSemibold", Font.subheadline.weight(.semibold))]
}

@MainActor
private final class Box {
    var frames: [String: [Double]] = [:]
}

// The target's font has other widths, so a title is told by the first reference Text of the same size,
// and only heights and the platter less the title are recorded as numbers.
private func report(_ r: Recorder, _ label: String, _ frames: [String: [Double]], _ references: [String]) {
    func isReference(_ key: String) -> Bool {
        references.contains { key == "text_" + $0 || key == "label_" + $0 || key.hasPrefix("label_" + $0 + "_") }
    }
    func first(_ frame: [Double], _ key: (String) -> String) -> String {
        references.first { name in
            guard let other = frames[key(name)] else { return false }
            return abs(other[2] - frame[2]) < 0.1 && abs(other[3] - frame[3]) < 0.1
        } ?? "none"
    }
    var styles: [String: String] = [:]
    var heights: [String: Double] = [:]
    var paddings: [String: [Double]] = [:]
    for (key, frame) in frames where !isReference(key) {
        heights[key] = frame[3]
        if key.hasSuffix("_button") {
            if let title = frames[key.dropLast(7) + "_title"] {
                paddings[String(key.dropLast(7))] = [frame[2] - title[2], frame[3] - title[3]]
            }
        } else if key.hasSuffix("_icon") {
            styles[key] = first(frame) { "label_" + $0 + "_icon" }
        } else if key.hasSuffix("_convenience") {
            let other = frames[key.dropLast(12) + "_button"] ?? [0, 0, 0, 0]
            let same = abs(other[2] - frame[2]) < 0.1 && abs(other[3] - frame[3]) < 0.1
            styles[key] = same ? "as the Label button" : "other"
        } else {
            styles[key] = first(frame) { "text_" + $0 }
        }
    }
    if heights.isEmpty { return }
    r.record(label + "Styles", styles)
    r.record(label + "Heights", heights, as: .geometry)
    if !paddings.isEmpty { r.record(label + "Paddings", paddings, as: .geometry) }
}

@MainActor
@discardableResult
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, box: Box = Box(), known: [String: [Double]] = [:]) -> [String: [Double]] {
    let seen = Box()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { value in MainActor.assumeIsolated { seen.frames = value } })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    var frames = seen.frames
    frames.merge(box.frames, uniquingKeysWith: { _, new in new })
    frames.merge(known, uniquingKeysWith: { own, _ in own })
    report(r, label, frames, candidates().map { $0.0 })
    return frames.filter { $0.key.hasPrefix("text_") }
}

@MainActor
private func subject(_ name: String, _ style: String, _ size: ControlSize, _ text: String = title) -> some View {
    Button(action: {}) { Text(text).measured(name + "_title") }
        .styled(style)
        .controlSize(size)
        .fixedSize()
        .measured(name + "_button")
}

@MainActor
private func references() -> some View {
    let fonts = candidates()
    return ForEach(fonts.indices, id: \.self) { index in
        Text(title).font(fonts[index].1).fixedSize().measured("text_" + fonts[index].0)
    }
}

private struct Padded: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.padding(4)
    }
}

private struct Rebordered: PrimitiveButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button(configuration).buttonStyle(.bordered)
    }
}

@MainActor
func probe_SwiftUI_Buttons_default_font_places(_ r: Recorder) {
    let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small)]
    let known = observe(r, "styles", ScrollView {
        VStack(spacing: 4) {
            ForEach(sizes.indices, id: \.self) { row in
                Button(action: {}) { Text(title).measured(sizes[row].0 + "_custom_title") }
                    .buttonStyle(Padded()).controlSize(sizes[row].1).fixedSize()
                    .measured(sizes[row].0 + "_custom_button")
                Button(action: {}) { Text(title).measured(sizes[row].0 + "_primitive_title") }
                    .buttonStyle(Rebordered()).controlSize(sizes[row].1).fixedSize()
                    .measured(sizes[row].0 + "_primitive_button")
                Text(title).controlSize(sizes[row].1).fixedSize().measured(sizes[row].0 + "_outside")
            }
            references()
        }
    })
    observe(r, "list", List {
        ForEach(sizes.indices, id: \.self) { row in
            subject(sizes[row].0 + "_none", "none", sizes[row].1)
            subject(sizes[row].0 + "_bordered", "bordered", sizes[row].1)
        }
    }, known: known)
}
