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
private func leadingHitFrame(_ bar: UINavigationBar) -> CGRect? {
    let point = CGPoint(x: bar.bounds.minX + 24, y: bar.bounds.minY + 20)
    guard let seed = bar.hitTest(point, with: nil), seed !== bar else { return nil }
    let initial = seed.convert(seed.bounds, to: bar)
    guard initial.width < bar.bounds.width else { return nil }
    var combined = initial
    for y in [CGFloat(8), 20, 32] {
        for x in stride(from: initial.minX + 4, to: initial.maxX, by: 4) {
            guard let hit = bar.hitTest(CGPoint(x: x, y: y), with: nil), hit !== bar else { continue }
            let frame = hit.convert(hit.bounds, to: bar)
            if frame.width < bar.bounds.width && initial.intersects(frame) { combined = combined.union(frame) }
        }
    }
    return combined
}

@MainActor
private func backLayout(_ r: Recorder, _ bar: UINavigationBar, title: String) {
    let button = leadingHitFrame(bar)
    var matchingLabels: [[String: Any]] = []
    func visit(_ view: UIView, hidden: Bool) {
        let invisible = hidden || view.isHidden || view.alpha == 0
        if let label = view as? UILabel, label.text == title, let font = label.font {
            let frame = label.convert(label.bounds, to: bar)
            let width = (title as NSString).size(withAttributes: [.font: font]).width
            var row: [String: Any] = ["text": title, "fontPointSize": Double(font.pointSize), "hidden": invisible,
                                      "verticalFrame": [Double(frame.minY), Double(frame.height)],
                                      "fitsMeasuredWidth": abs(frame.width - width) <= 1]
            if let button {
                row["insideButton"] = button.contains(frame)
                row["centeredInButton"] = abs(frame.midX - button.midX) <= 1
            }
            matchingLabels.append(row)
        }
        for child in view.subviews { visit(child, hidden: invisible) }
    }
    visit(bar, hidden: false)
    r.record("backLabels", matchingLabels.map { row in
        row.filter { $0.key != "verticalFrame" }
    })
    if !matchingLabels.isEmpty {
        r.record("backLabelVertical", matchingLabels.map { $0["verticalFrame"] as? [Double] ?? [] }, as: .geometry)
    }
    r.record("barWidth", Double(bar.bounds.width), as: .geometry)
    r.record("buttonExists", button != nil)
    if let button {
        r.record("buttonVerticalAndOrigin", [Double(button.minX), Double(button.minY), Double(button.height)], as: .geometry)
    }
    r.record("buttonSquare", button.map { abs($0.width - $0.height) <= 1 })
}

@MainActor
func probe_UIKit_UINavigationController_hits_fit_long_near_high(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = String(repeating: "Chapter heading ", count: 7)
    a.navigationItem.backButtonTitle = "Return to the previous chapter"
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    if let title = a.navigationItem.backButtonTitle { backLayout(r, nav.navigationBar, title: title) }
}
