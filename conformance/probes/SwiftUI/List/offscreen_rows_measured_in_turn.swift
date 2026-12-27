// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var built: Set<Int> = []
    var appeared: Set<Int> = []
    var open: (() -> Void)?
    var close: (() -> Void)?
}

// A red row of a fixed height that notes when its body is evaluated.
private struct Noting: View {
    let row: Int
    let height: CGFloat
    let journal: Journal

    var body: some View {
        let _ = journal.built.insert(row)
        Color.red.frame(height: height)
            .onAppear { journal.appeared.insert(row) }
    }
}

private struct Owner: View {
    let heights: [CGFloat]
    let journal: Journal
    @State private var shown = false

    var body: some View {
        TabView {
            Tab("First", systemImage: "star") {
                List(heights.indices, id: \.self) { i in
                    Noting(row: i, height: heights[i], journal: journal)
                }
            }
            Tab("Second", systemImage: "heart") { Color.blue }
        }
        .onAppear {
            journal.open = { shown = true }
            journal.close = { shown = false }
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
    ProbeRunLoop.run(for: 0.05)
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

// The rows whose body was evaluated, and those that appeared, since the checkpoint before, in ascending order.
@MainActor
private func observe(_ r: Recorder, _ key: String, _ window: UIWindow, _ scroll: UIScrollView, _ journal: Journal) {
    r.record(key + "Orientation", window.windowScene?.effectiveGeometry.interfaceOrientation.rawValue ?? 0)
    r.record(key + "Built", journal.built.sorted())
    r.record(key + "Appeared", journal.appeared.sorted())
    journal.built = []
    journal.appeared = []
    r.record(key + "ContentSize", [Double(scroll.contentSize.width), Double(scroll.contentSize.height)], as: .geometry)
    r.record(key + "Offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
    r.record(key + "Bounds", numbers(scroll.bounds), as: .geometry)
    let marks = scroll.subviews.filter { abs($0.bounds.width - 3) < 0.5 }.map { numbers($0.frame) }
    r.record(key + "Indicator", marks, as: marks.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_List_offscreen_rows_measured_in_turn(_ r: Recorder) {
    guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else {
        r.record("sceneAvailable", false)
        return
    }
    // 18 rows of 50 points reach below the portrait screen; only the 12 after them differ.
    let shared = [CGFloat](repeating: 50, count: 18)
    let rising: [CGFloat] = (0..<12).map { 30 + CGFloat($0) * 10 }
    let cases: [(String, [CGFloat])] = [
        ("rising", shared + rising),
        ("falling", shared + rising.reversed()),
        ("tall", shared + [CGFloat](repeating: 140, count: 12)),
    ]
    let original = scene.keyWindow
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    for (kind, heights) in cases {
        let journal = Journal()
        let host = UIHostingController(rootView: Owner(heights: heights, journal: journal))
        let window = UIWindow(windowScene: scene)
        window.overrideUserInterfaceStyle = .light
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer {
            host.dismiss(animated: false)
            turn(window, to: .portrait, mask: .portrait)
            journal.open = nil
            journal.close = nil
            window.isHidden = true
            window.rootViewController = nil
        }
        settle(window)
        turn(window, to: .portrait, mask: .portrait)
        let scrolls = descendants(window).compactMap { $0 as? UIScrollView }
        guard let scroll = scrolls.first(where: { $0.contentSize.height > $0.bounds.height }) else {
            r.record(kind + "Scroller", false)
            continue
        }
        observe(r, kind + "Before", window, scroll, journal)
        journal.open?()
        settle(window)
        observe(r, kind + "Covered", window, scroll, journal)
        turn(window, to: .landscapeRight, mask: .landscapeRight)
        observe(r, kind + "Turned", window, scroll, journal)
        journal.close?()
        settle(window)
        observe(r, kind + "Dismissed", window, scroll, journal)
        turn(window, to: .portrait, mask: .portrait)
        observe(r, kind + "Back", window, scroll, journal)
    }
}
