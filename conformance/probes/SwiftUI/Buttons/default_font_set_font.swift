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

// Short: with a long title the twenty buttons take the target longer to lay out than a probe may run.
private let title = "Waffle 0"

// One regular Text of each style that a title here may have; their heights differ.
@MainActor
private func candidates() -> [(String, Font)] {
    [("body", .body), ("subheadline", .subheadline), ("title3", .title3), ("largeTitle", .largeTitle)]
}

@MainActor
private final class Box {
    var frames: [String: [Double]] = [:]
}

// The target's font has other widths and only a regular and a bold face, so a title is told by the regular Text of the same size,
// or else as heavier than the regular Text of the same height. Only heights and the platter less the title are numbers.
private func report(_ r: Recorder, _ label: String, _ frames: [String: [Double]]) {
    let names = ["body", "subheadline", "title3", "largeTitle"]
    func style(_ frame: [Double]) -> String {
        for name in names {
            guard let other = frames["text_" + name], abs(other[3] - frame[3]) < 0.1 else { continue }
            if abs(other[2] - frame[2]) < 0.1 { return name }
            if frame[2] > other[2] { return name + ", heavier" }
        }
        return "none"
    }
    var styles: [String: String] = [:]
    var heights: [String: Double] = [:]
    var paddings: [String: [Double]] = [:]
    for (key, frame) in frames where !key.hasPrefix("text_") {
        heights[key] = frame[3]
        if key.hasSuffix("_title") {
            styles[key] = style(frame)
        } else if let title = frames[key.dropLast(7) + "_title"] {
            paddings[String(key.dropLast(7))] = [frame[2] - title[2], frame[3] - title[3]]
        }
    }
    if styles.isEmpty { r.record(label + "Missing", true); return }
    r.record(label + "Styles", styles)
    r.record(label + "Heights", heights, as: .geometry)
    r.record(label + "Paddings", paddings, as: .geometry)
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ label: String, _ root: V, box: Box = Box()) {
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
    report(r, label, frames)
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
    observe(r, "frames", ScrollView {
        VStack(spacing: 4) {
            setFonts("miniBordered", "bordered", .mini)
            setFonts("miniBorderless", "borderless", .mini)
            setFonts("smallBordered", "bordered", .small)
            setFonts("smallBorderless", "borderless", .small)
            references()
        }
    })
}
