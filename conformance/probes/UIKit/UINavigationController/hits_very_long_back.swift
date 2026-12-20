// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}
private func edgeValues(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
private func hits(_ r: Recorder, _ key: String, _ bar: UINavigationBar) {
    var results: [[String: Any]] = []
    for y in [CGFloat(8), 20, 32, 44] {
        for x in stride(from: CGFloat(8), through: min(160, bar.bounds.width - 1), by: 8) {
            let point = CGPoint(x: x, y: y)
            let hit = bar.hitTest(point, with: nil)
            var row: [String: Any] = ["point": [Double(x), Double(y)], "relation": hit == nil ? "nil" : hit === bar ? "bar" : "descendant"]
            if let hit, hit !== bar { row["frame"] = rectValues(hit.convert(hit.bounds, to: bar)) }
            results.append(row)
        }
    }
    r.record(key, results)
}

@MainActor
private func backLayout(_ r: Recorder, _ bar: UINavigationBar, title: String) {
    var matchingLabels: [[String: Any]] = []
    func visit(_ view: UIView, hidden: Bool) {
        let invisible = hidden || view.isHidden || view.alpha == 0
        if let label = view as? UILabel, label.text == title, let font = label.font {
            let frame = label.convert(label.bounds, to: bar)
            let width = (title as NSString).size(withAttributes: [.font: font]).width
            matchingLabels.append(["text": title, "fontPointSize": Double(font.pointSize),
                                   "ascender": Double(font.ascender), "descender": Double(font.descender),
                                   "lineHeight": Double(font.lineHeight), "measuredWidth": Double(width),
                                   "frame": rectValues(frame), "hidden": invisible])
        }
        for child in view.subviews { visit(child, hidden: invisible) }
    }
    visit(bar, hidden: false)
    r.record("backLabels", matchingLabels)
    r.record("barWidth", Double(bar.bounds.width))
    // Union the public hit frames from the leading half of the bar, excluding the bar itself.
    var combined: CGRect?
    for y in [CGFloat(8), 20, 32, 44] {
        for x in stride(from: CGFloat(4), through: bar.bounds.midX, by: 4) {
            guard let hit = bar.hitTest(CGPoint(x: x, y: y), with: nil), hit !== bar else { continue }
            let frame = hit.convert(hit.bounds, to: bar)
            combined = combined.map { $0.union(frame) } ?? frame
        }
    }
    r.record("combinedLeadingHitFrame", combined.map(rectValues))
}

@MainActor
func probe_UIKit_UINavigationController_hits_very_long_back(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    a.navigationItem.backButtonTitle = "Return to the previous chapter of the collection of selected works"
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    hits(r, "pushed", nav.navigationBar)
    if let title = a.navigationItem.backButtonTitle { backLayout(r, nav.navigationBar, title: title) }
}
