// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private final class Journal {
    var push: (() -> Void)?
}

private struct InlineRoot: View {
    let journal: Journal
    let title: String
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            Color.red.navigationDestination(for: Int.self) { _ in
                Color.red.navigationTitle(title)
            }
        }
        .onAppear { journal.push = { path.append(1) } }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_navigation_title_accessibility_inline_offset_window(_ r: Recorder) {
    let title = "Detail"
    let journal = Journal()
    let root = InlineRoot(journal: journal, title: title)
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: CGRect(x: 30, y: 100, width: 340, height: 650))
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    journal.push?()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    journal.push = nil
    r.record("windowFrame", rectValues(window.frame), as: .geometry)
    let labels = descendants(host.view).compactMap { $0 as? UILabel }.filter { $0.text == title }
    r.record("labelCount", labels.count)
    for (index, label) in labels.enumerated() {
        let key = "title" + String(index)
        r.record(key + ".text", label.text)
        r.record(key + ".pointSize", label.font.map { Double($0.pointSize) })
        r.record(key + ".hidden", label.isHidden)
        r.record(key + ".rootFrame", rectValues(label.convert(label.bounds, to: window)), as: .geometry)
        r.record(key + ".isElement", label.isAccessibilityElement)
        r.record(key + ".label", label.accessibilityLabel)
        r.record(key + ".value", label.accessibilityValue)
        let traits: UIAccessibilityTraits = label.accessibilityTraits
        r.record(key + ".traits", UInt64(traits.rawValue))
        r.record(key + ".accessibilityFrame", rectValues(label.accessibilityFrame), as: .geometry)
    }
    r.snapshotCurrent("hierarchy", window)
}
