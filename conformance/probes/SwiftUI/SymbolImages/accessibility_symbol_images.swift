// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light,
                              inspect: (UIWindow, [String: [Double]]) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated { journal.frames = found }
        })
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
    inspect(window, journal.frames)
}

@MainActor
private func record(_ r: Recorder, _ key: String, _ frames: [String: [Double]]) {
    r.record(key + "Count", frames.count)
    if !frames.isEmpty { r.record(key, frames, as: .geometry) }
}

// The accessibility elements under a window, in the order of a walk through views and element lists.
@MainActor
private func elements(of window: UIWindow) -> [[String: Any]] {
    var found: [[String: Any]] = []
    var seen: Set<ObjectIdentifier> = []
    var pending: [NSObject] = [window]
    var steps = 0
    while !pending.isEmpty, steps < 500 {
        steps += 1
        let next = pending.removeFirst()
        guard seen.insert(ObjectIdentifier(next)).inserted else { continue }
        if next.isAccessibilityElement {
            found.append([
                "label": next.accessibilityLabel ?? "",
                "value": next.accessibilityValue ?? "",
                "image": next.accessibilityTraits.contains(.image),
                "button": next.accessibilityTraits.contains(.button),
                "staticText": next.accessibilityTraits.contains(.staticText)
            ])
            continue
        }
        if let listed = next.accessibilityElements {
            pending.append(contentsOf: listed.compactMap { $0 as? NSObject })
            continue
        }
        let count = next.accessibilityElementCount()
        if count != NSNotFound, count > 0 {
            for index in 0..<min(count, 50) {
                if let element = next.accessibilityElement(at: index) as? NSObject { pending.append(element) }
            }
            continue
        }
        if let view = next as? UIView { pending.append(contentsOf: view.subviews) }
    }
    return found
}

@MainActor
func probe_SwiftUI_SymbolImages_accessibility_symbol_images(_ r: Recorder) {
    present(VStack(spacing: 20) {
        Image(systemName: "trash")
        Image(systemName: "xmark")
        Image(systemName: "gearshape")
        Label("Alpha", systemImage: "trash")
        Button(action: {}) { Image(systemName: "plus") }
        Image(systemName: "Trash")
    }) { window, _ in
        r.record("elements", elements(of: window))
    }
}
