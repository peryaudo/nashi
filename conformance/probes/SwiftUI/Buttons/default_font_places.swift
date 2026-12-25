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

// A bar item's preferences do not reach the content, so its frame is stored as it is read.
private extension View {
    @MainActor func stored(_ name: String, in box: Box) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                let _ = box.frames[name] = [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]
                Color.clear
            }
        }
    }
}

@MainActor
private func bar(_ r: Recorder, _ name: String, _ style: String, _ size: ControlSize) {
    let box = Box()
    observe(r, "bar_" + name, NavigationStack {
        Text(title).toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {}) { Text(title).stored("title", in: box) }
                    .styled(style)
                    .controlSize(size)
                    .stored("button", in: box)
            }
        }
    }, box: box)
}

@MainActor
func probe_SwiftUI_Buttons_default_font_places(_ r: Recorder) {
    let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small)]
    observe(r, "list", List {
        ForEach(sizes.indices, id: \.self) { row in
            subject(sizes[row].0 + "_none", "none", sizes[row].1)
            subject(sizes[row].0 + "_bordered", "bordered", sizes[row].1)
        }
    })
    for (name, size) in sizes {
        bar(r, name + "_none", "none", size)
        bar(r, name + "_bordered", "bordered", size)
    }
    observe(r, "styles", ScrollView {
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
}
