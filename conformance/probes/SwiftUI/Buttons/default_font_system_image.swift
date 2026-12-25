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
private func imageLabel(_ name: String) -> some View {
    Label {
        Text(title).measured(name + "_title")
    } icon: {
        Image(systemName: "star").measured(name + "_icon")
    }
}

@MainActor
func probe_SwiftUI_Buttons_default_font_system_image(_ r: Recorder) {
    let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small)]
    let styles = ["bordered", "borderless"]
    let fonts = candidates()
    observe(r, "frames", ScrollView {
        VStack(spacing: 4) {
            ForEach(sizes.indices, id: \.self) { row in
                ForEach(styles, id: \.self) { style in
                    Button(title, systemImage: "star", action: {})
                        .styled(style).controlSize(sizes[row].1).fixedSize()
                        .measured(sizes[row].0 + "_" + style + "_convenience")
                    Button(action: {}) { imageLabel(sizes[row].0 + "_" + style) }
                        .styled(style).controlSize(sizes[row].1).fixedSize()
                        .measured(sizes[row].0 + "_" + style + "_button")
                }
                Text(title).controlSize(sizes[row].1).fixedSize().measured(sizes[row].0 + "_outside")
            }
            ForEach(fonts.indices, id: \.self) { index in
                imageLabel("label_" + fonts[index].0).font(fonts[index].1).fixedSize()
                    .measured("label_" + fonts[index].0)
                Text(title).font(fonts[index].1).fixedSize().measured("text_" + fonts[index].0)
            }
        }
    })
}
