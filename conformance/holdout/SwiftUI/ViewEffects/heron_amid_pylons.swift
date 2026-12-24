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

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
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
func probe_SwiftUI_ViewEffects_heron_amid_pylons(_ r: Recorder) {
    let host = UIHostingController(rootView: VStack(spacing: -4) {
        Text(verbatim: "amber").zIndex(1)
        Text(verbatim: "birch")
        Text(verbatim: "cedar").zIndex(3)
        Text(verbatim: "dune").zIndex(-4)
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    var labels: [String] = []
    var seen: Set<ObjectIdentifier> = []
    var pending: [NSObject] = [host.view]
    while !pending.isEmpty, seen.count < 500 {
        let next = pending.removeFirst()
        guard seen.insert(ObjectIdentifier(next)).inserted else { continue }
        if next.isAccessibilityElement, let label = next.accessibilityLabel { labels.append(label) }
        var children: [NSObject] = (next.accessibilityElements ?? []).compactMap { $0 as? NSObject }
        if children.isEmpty, let view = next as? UIView { children = view.subviews }
        pending.insert(contentsOf: children, at: 0)
    }
    r.record("labels", labels)
}
