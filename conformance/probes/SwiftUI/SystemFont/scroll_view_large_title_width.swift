// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func shows(_ view: UIView) -> Bool {
    var current: UIView? = view
    while let node = current {
        if node.isHidden || node.alpha < 0.01 { return false }
        current = node.superview
    }
    return true
}

// The width of the large title's label over a scroll view, in the system font.
@MainActor
func probe_SwiftUI_SystemFont_scroll_view_large_title_width(_ r: Recorder) {
    let host = UIHostingController(rootView: NavigationStack {
        ScrollView(.horizontal) { Color.red.frame(width: 1000, height: 80) }.navigationTitle("Rows")
    }.environment(\.locale, Locale(identifier: "en_US_POSIX")))
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()
    let widths = descendants(host.view).compactMap { $0 as? UILabel }
        .filter { $0.text == "Rows" && shows($0) }
        .map { Double($0.bounds.width) }.sorted()
    r.record("widths", widths, as: widths.isEmpty ? .value : .geometry)
}
