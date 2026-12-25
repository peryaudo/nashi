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
    [("body", .body), ("callout", .callout), ("subheadline", .subheadline), ("footnote", .footnote),
     ("caption", .caption), ("caption2", .caption2), ("headline", .headline), ("title3", .title3),
     ("bodyMedium", Font.body.weight(.medium)), ("bodySemibold", Font.body.weight(.semibold)),
     ("calloutMedium", Font.callout.weight(.medium)), ("calloutSemibold", Font.callout.weight(.semibold)),
     ("subheadlineMedium", Font.subheadline.weight(.medium)), ("subheadlineSemibold", Font.subheadline.weight(.semibold)),
     ("footnoteMedium", Font.footnote.weight(.medium)), ("footnoteSemibold", Font.footnote.weight(.semibold))]
}

@MainActor
private final class Box {
    var frames: [String: [Double]] = [:]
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
    if frames.isEmpty { r.record(label, frames) }
    else { r.record(label, frames, as: .geometry) }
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
            Text(title).font(.largeTitle).fixedSize().measured("text_largeTitle")
            Text(title).font(.largeTitle).bold().fixedSize().measured("text_largeTitleBold")
            ForEach(fonts.indices, id: \.self) { index in
                Text(title).font(fonts[index].1).bold().fixedSize().measured("bold_" + fonts[index].0)
            }
        }
    })
}
