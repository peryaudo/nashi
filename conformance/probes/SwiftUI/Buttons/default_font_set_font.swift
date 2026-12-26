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
    [("body", .body), ("subheadline", .subheadline), ("bodySemibold", Font.body.weight(.semibold)),
     ("subheadlineSemibold", Font.subheadline.weight(.semibold)), ("title3", .title3), ("largeTitle", .largeTitle),
     ("bodyWeightBold", Font.body.weight(.bold)), ("subheadlineWeightBold", Font.subheadline.weight(.bold))]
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
    func first(_ frame: [Double], _ order: [String], _ key: (String) -> String) -> String {
        order.first { name in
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
            styles[key] = first(frame, references) { "label_" + $0 + "_icon" }
        } else if key.hasSuffix("_convenience") {
            let other = frames[key.dropLast(12) + "_button"] ?? [0, 0, 0, 0]
            let same = abs(other[2] - frame[2]) < 0.1 && abs(other[3] - frame[3]) < 0.1
            styles[key] = same ? "as the Label button" : "other"
        } else {
            // A title under a weight is first held against the Text under the same modifier: two weights may have one width.
            var order = references
            if key.hasSuffix("_weight_title") { order = ["subheadlineWeightBold", "bodyWeightBold"] + order }
            if key.hasSuffix("_bold_title") { order = ["subheadlineBold", "bodyBold"] + order }
            styles[key] = first(frame, order) { "text_" + $0 }
        }
    }
    if styles.isEmpty { r.record(label + "Missing", true); return }
    r.record(label + "Styles", styles)
    r.record(label + "Heights", heights, as: .geometry)
    if !paddings.isEmpty { r.record(label + "Paddings", paddings, as: .geometry) }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, box: Box = Box(), references: [String]? = nil) {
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
    report(r, label, frames, references ?? candidates().map { $0.0 })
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

@MainActor
private func setFonts(_ name: String, _ style: String, _ size: ControlSize) -> some View {
    VStack(spacing: 4) {
        subject(name + "_around", style, size).font(.title3)
        Button(action: {}) { Text(title).font(.largeTitle).measured(name + "_onLabel_title") }
            .styled(style).controlSize(size).fixedSize().measured(name + "_onLabel_button")
        Button(action: {}) { Text(title).font(.largeTitle).measured(name + "_both_title") }
            .styled(style).controlSize(size).font(.title3).fixedSize().measured(name + "_both_button")
        subject(name + "_weight", style, size).fontWeight(.bold)
        subject(name + "_bold", style, size).bold()
    }
}

@MainActor
func probe_SwiftUI_Buttons_default_font_set_font(_ r: Recorder) {
    let fonts = candidates()
    observe(r, "frames", ScrollView {
        VStack(spacing: 4) {
            setFonts("miniBordered", "bordered", .mini)
            setFonts("miniBorderless", "borderless", .mini)
            setFonts("smallBordered", "bordered", .small)
            setFonts("smallBorderless", "borderless", .small)
            references()
            Text(title).font(.body).bold().fixedSize().measured("text_bodyBold")
            Text(title).font(.subheadline).bold().fixedSize().measured("text_subheadlineBold")
        }
    }, references: fonts.map { $0.0 } + ["bodyBold", "subheadlineBold"])
}
