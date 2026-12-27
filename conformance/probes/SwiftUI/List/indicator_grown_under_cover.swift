// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var open: (() -> Void)?
    var close: (() -> Void)?
    var grow: (() -> Void)?
}

// Rows of 50 points: 5 fit on the screen, 30 do not.
private struct Owner: View {
    let journal: Journal
    @State private var count: Int
    @State private var shown = false

    init(count: Int, journal: Journal) {
        self.journal = journal
        _count = State(initialValue: count)
    }

    var body: some View {
        TabView {
            Tab("First", systemImage: "star") {
                List(0..<count, id: \.self) { _ in Color.red.frame(height: 50) }
            }
            Tab("Second", systemImage: "heart") { Color.blue }
        }
        .onAppear {
            journal.open = { shown = true }
            journal.close = { shown = false }
            journal.grow = { count = 30 }
        }
        .fullScreenCover(isPresented: $shown) { Color.green }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// Asks for the orientation and waits until the screen stands so. The host supports every one.
@MainActor
private func turn(_ window: UIWindow, to orientation: UIInterfaceOrientation,
                  mask: UIInterfaceOrientationMask) {
    guard let scene = window.windowScene else { return }
    scene.requestGeometryUpdate(UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: mask)) { _ in }
    ProbeRunLoop.run(until: { scene.effectiveGeometry.interfaceOrientation == orientation }, timeout: 0.35)
    settle(window)
}

// The list's scroll view is the first one in the tab; the caller keeps it, as a cover may take it
// off the window.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow, _ scroll: UIScrollView) {
    r.record(key + "Orientation", window.windowScene?.effectiveGeometry.interfaceOrientation.rawValue ?? 0)
    r.record(key + "Presented", window.rootViewController?.presentedViewController != nil)
    r.record(key + "InWindow", scroll.window != nil)
    r.record(key + "Bounds", numbers(scroll.bounds), as: .geometry)
    r.record(key + "ContentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
    r.record(key + "Offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
    let inset = scroll.adjustedContentInset
    r.record(key + "Adjusted", [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)],
             as: .geometry)
    let marks = scroll.subviews.filter { abs($0.bounds.width - 3) < 0.5 }.map { numbers($0.frame) }
    r.record(key + "Indicator", marks, as: marks.isEmpty ? .value : .geometry)
}

// The cover is opened, the list behind it given 30 rows, the screen turned, the cover dismissed in
// landscape, and then portrait restored.
@MainActor
func probe_SwiftUI_List_indicator_grown_under_cover(_ r: Recorder) {
    for (kind, count) in [("fitting", 5), ("overflowing", 30)] {
        let journal = Journal()
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
            r.record("sceneAvailable", false)
            return
        }
        let host = UIHostingController(rootView: Owner(count: count, journal: journal))
        let original = scene.keyWindow
        let animations = UIView.areAnimationsEnabled
        UIView.setAnimationsEnabled(false)
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer {
            host.dismiss(animated: false)
            if scene.effectiveGeometry.interfaceOrientation != .portrait {
                turn(window, to: .portrait, mask: .portrait)
            }
            journal.open = nil
            journal.close = nil
            journal.grow = nil
            window.isHidden = true
            window.rootViewController = nil
            original?.makeKey()
            UIView.setAnimationsEnabled(animations)
        }
        settle(window)
        let scrolls = descendants(window).compactMap { $0 as? UIScrollView }
        guard let scroll = scrolls.first else {
            r.record(kind + "Scroller", false)
            continue
        }
        observe(r, kind + "Before", window, scroll)
        journal.open?()
        settle(window)
        observe(r, kind + "Covered", window, scroll)
        journal.grow?()
        settle(window)
        observe(r, kind + "Grown", window, scroll)
        turn(window, to: .landscapeRight, mask: .landscapeRight)
        observe(r, kind + "Turned", window, scroll)
        journal.close?()
        settle(window)
        observe(r, kind + "Dismissed", window, scroll)
        turn(window, to: .portrait, mask: .portrait)
        observe(r, kind + "Back", window, scroll)
    }
}
