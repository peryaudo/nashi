// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
private func views(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap { views($0) } }

@MainActor
private func titles(_ window: UIWindow, _ title: String) -> [[String: Any]] {
    views(window).compactMap { $0 as? UILabel }.filter { $0.text == title }.map { label in
        var owner = "other"
        var opacity = 1.0
        var hiddenAbove = false
        var current: UIView? = label
        while let view = current {
            if view is UINavigationBar { owner = "bar" }
            if view is UIScrollView && owner == "other" { owner = "list" }
            opacity *= Double(view.alpha)
            if view !== label && view.isHidden { hiddenAbove = true }
            current = view.superview
        }
        let frame = label.convert(label.bounds, to: window)
        return ["owner": owner, "pointSize": Double(label.font.pointSize),
                "frame": [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)],
                "hidden": label.isHidden, "hiddenAbove": hiddenAbove,
                "alpha": Double(label.alpha), "opacity": opacity]
    }
}

@MainActor
func probe_SwiftUI_NavigationStack_scrolled_title_descending_offsets(_ r: Recorder) {
    let title = "Root"
    let host = UIHostingController(rootView: NavigationStack {
        List {
            ForEach(0..<40, id: \.self) { _ in Color.clear.frame(height: 44) }
        }
        .navigationTitle(title)
    })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.1)
        window.layoutIfNeeded()
    }
    settle()
    guard let scroll = views(host.view).compactMap({ $0 as? UIScrollView }).first else {
        r.record("scrollView", false)
        return
    }
    r.record("scrollView", true)
    let rest = scroll.contentOffset
    r.record("restOffset", Double(rest.y), as: .geometry)
    r.record("initialTitles", titles(window, title), as: .geometry)
    let distances: [CGFloat] = [200, 60, 44, 30, 0]
    for (index, distance) in distances.enumerated() {
        scroll.setContentOffset(CGPoint(x: rest.x, y: rest.y + distance), animated: false)
        settle()
        let step = "step" + String(index)
        r.record(step + "Distance", Double(distance))
        r.record(step + "OffsetPastRest", Double(scroll.contentOffset.y - rest.y), as: .geometry)
        r.record(step + "Titles", titles(window, title), as: .geometry)
    }
}
