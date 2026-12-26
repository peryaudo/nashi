// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import Observation
import ProbeKit

@Observable
private final class Model {
    var ids = Array(0..<30)
}

private enum Place {
    case window, below, between, sheet, sheetBelow, pushed, tab
}

private struct Rows: View {
    let model: Model
    let isForm: Bool
    let varied: Bool

    var body: some View {
        if isForm {
            Form { rows }
        } else {
            List { rows }
        }
    }

    // Each row is chosen by a condition; every fifth is a button.
    private var rows: some View {
        ForEach(model.ids, id: \.self) { i in
            let height: CGFloat = varied ? [20, 60, 100][i % 3] : 44
            if i % 5 == 1 {
                Button(action: {}) { Color.blue.frame(height: height) }
            } else {
                Color.red.frame(height: height)
            }
        }
    }
}

private struct Screen: View {
    let place: Place
    let rows: Rows

    var body: some View {
        switch place {
        case .window:
            rows
        case .below:
            VStack(spacing: 16) {
                Color.green.frame(height: 44)
                Color.yellow.frame(height: 100)
                rows
            }
        case .between:
            VStack(spacing: 16) {
                Color.green.frame(height: 44)
                rows.frame(height: 300)
                Color.yellow.frame(height: 100)
            }
        case .sheet:
            Color.white.sheet(isPresented: .constant(true)) { rows.interactiveDismissDisabled() }
        case .sheetBelow:
            Color.white.sheet(isPresented: .constant(true)) {
                VStack(spacing: 16) {
                    Color.green.frame(height: 44)
                    Color.yellow.frame(height: 100)
                    rows
                }
                .interactiveDismissDisabled()
            }
        case .pushed:
            NavigationStack(path: .constant([1])) {
                Color.white.navigationDestination(for: Int.self) { _ in rows }
            }
        case .tab:
            TabView {
                rows.tabItem { Text("Rows") }
            }
        }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// The row views are the scroll view's direct subviews that are wider than an indicator and have subviews.
// They are listed from top to bottom, whatever their order among the subviews.
@MainActor
private func capture(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let scrolls = descendants(window).compactMap { $0 as? UIScrollView }
    r.record(key + "ScrollCount", scrolls.count)
    guard let scroll = scrolls.first else { return }
    r.record(key + "ScrollFrame", numbers(scroll.convert(scroll.bounds, to: nil)), as: .geometry)
    r.record(key + "Offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)], as: .geometry)
    let cells = scroll.subviews
        .filter { $0.bounds.width > 3.5 && !$0.subviews.isEmpty }
        .map { (frame: numbers($0.convert($0.bounds, to: nil)), hidden: $0.isHidden) }
        .sorted { ($0.frame[1], $0.frame[0], $0.frame[3]) < ($1.frame[1], $1.frame[0], $1.frame[3]) }
    r.record(key + "CellCount", cells.count)
    r.record(key + "CellFrames", cells.map { $0.frame }, as: cells.isEmpty ? .value : .geometry)
    r.record(key + "CellHidden", cells.map { $0.hidden })
    let marks = scroll.subviews
        .filter { abs($0.bounds.width - 3) < 0.5 }
        .map { numbers($0.convert($0.bounds, to: nil)) }
    r.record(key + "Indicator", marks, as: marks.isEmpty ? .value : .geometry)
}

// Shows the screen in a full-screen window of its own, without animations, and restores the previous key window.
@MainActor
private func mounted(_ screen: Screen, _ use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: screen)
    let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        host.dismiss(animated: false)
        settle(window)
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

@MainActor
func probe_SwiftUI_List_cells_list_row_changes(_ r: Recorder) {
    for (heights, varied) in [("one", false), ("several", true)] {
        let model = Model()
        mounted(Screen(place: .window, rows: Rows(model: model, isForm: false, varied: varied))) { window in
            @MainActor func step(_ key: String, _ change: () -> Void) {
                change()
                settle(window)
                capture(r, heights + key, window)
            }
            step("Rest") {}
            step("InsertedBelow") { model.ids.insert(100, at: 25) }
            step("RemovedBelow") { model.ids.removeAll { $0 == 27 } }
            step("Scrolled") {
                guard let scroll = descendants(window).compactMap({ $0 as? UIScrollView }).first else { return }
                let y = 700 - scroll.adjustedContentInset.top
                scroll.setContentOffset(CGPoint(x: 0, y: y), animated: false)
            }
            step("InsertedAbove") { model.ids.insert(101, at: 1) }
            step("RemovedAbove") { model.ids.removeAll { $0 == 2 } }
        }
    }
}
