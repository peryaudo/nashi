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

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// The shown views of one class in the window, from top to bottom and leading to trailing.
@MainActor
private func views<T: UIView>(_ type: T.Type, _ window: UIWindow) -> [T] {
    descendants(window).compactMap { $0 as? T }
        .sorted {
            let a = $0.convert($0.bounds, to: window), b = $1.convert($1.bounds, to: window)
            return (a.minY, a.minX) < (b.minY, b.minX)
        }
}

private func number(_ value: CGFloat) -> Any {
    value.isFinite ? (Double(value) * 1_000_000).rounded() / 1_000_000 : "notFinite"
}

// Window frame, bounds, transform, corner radius, alpha and visibility of one view.
@MainActor
private func describe(_ r: Recorder, _ key: String, _ view: UIView, _ window: UIWindow) {
    let frame = view.convert(view.bounds, to: window)
    r.record(key + "Frame", box(frame), as: .geometry)
    r.record(key + "Bounds", box(view.bounds), as: .geometry)
    let t = view.transform
    r.record(key + "Transform", [number(t.a), number(t.b), number(t.c), number(t.d)])
    r.record(key + "Layer", [number(view.layer.cornerRadius), number(view.alpha), view.isHidden ? 1 : 0] as [Any])
}

// The control and the views below it whose class is exactly UIView or UIImageView.
@MainActor
private func describeTree(_ r: Recorder, _ key: String, _ control: UIView, _ window: UIWindow) {
    describe(r, key, control, window)
    let parts = descendants(control).dropFirst().filter {
        type(of: $0) == UIView.self || type(of: $0) == UIImageView.self
    }
    r.record(key + "PartCount", parts.count)
    for (index, part) in parts.enumerated() {
        describe(r, key + "Part" + String(index), part, window)
    }
}

@MainActor
private func components(_ color: UIColor?, _ view: UIView) -> [Double] {
    guard let color else { return [] }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
}

// The public activity indicator views and the view tree of a plain and a red indicator at each size.
@MainActor
func probe_SwiftUI_FormControls_control_size_spinner_indicator(_ r: Recorder) {
    for (styleName, style) in styles {
        let journal = Journal()
        let root = VStack(spacing: 8) {
            ForEach(sizes.indices, id: \.self) { index in
                VStack(spacing: 8) {
                    ProgressView()
                    ProgressView().tint(Color.red)
                }.controlSize(sizes[index].1)
            }
        }
        present(root, style: style, journal: journal) { window in
            let key = styleName
            let found = views(UIActivityIndicatorView.self, window)
            r.record(key + "Count", found.count)
            for (index, view) in found.enumerated() {
                let own = key + "Indicator" + String(index)
                describe(r, own, view, window)
                r.record(own + "Style", view.style.rawValue)
                let color = components(view.color, view)
                if color.isEmpty { r.record(own + "Color", color) }
                else { r.record(own + "Color", color, as: .color) }
            }
            if let root = window.rootViewController?.view {
                r.snapshotCurrent(key + "Tree", root)
            }
        }
    }
}
