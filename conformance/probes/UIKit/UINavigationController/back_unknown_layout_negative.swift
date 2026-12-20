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
private func labels(_ r: Recorder, _ key: String, _ bar: UINavigationBar) {
    var values: [[String: Any]] = []
    let available = bar.bounds.inset(by: bar.safeAreaInsets)
    func visit(_ view: UIView, hidden: Bool) {
        let invisible = hidden || view.isHidden || view.alpha == 0
        if let label = view as? UILabel {
            let frame = label.convert(label.bounds, to: bar)
            var row: [String: Any] = ["text": label.text as Any? ?? NSNull(),
                                      "size": Double(label.font?.pointSize ?? 0), "hidden": invisible,
                                      "verticalFrame": [Double(frame.minY), Double(frame.height)],
                                      "barHeight": Double(available.height), "barWidth": Double(available.width)]
            if let container = label.superview {
                let bounds = container.convert(container.bounds, to: bar)
                row["containerVertical"] = [Double(bounds.minY), Double(bounds.height)]
            }
            let leading = frame.minX - available.minX
            let trailing = available.maxX - frame.maxX
            row["centered"] = abs(frame.midX - available.midX) <= 1
            if let font = label.font {
                let measured = ((label.text ?? "") as NSString).size(withAttributes: [.font: font])
                let clipped = measured.width > frame.width + 1
                row["clipped"] = clipped
                row["fitsMeasuredWidth"] = abs(frame.width - measured.width) <= 1
                if !clipped { row["widthMinusMeasurement"] = Double(frame.width - measured.width) }
                if clipped || !((row["centered"] as? Bool) ?? false) {
                    row["leadingMargin"] = Double(leading)
                    if clipped { row["trailingMargin"] = Double(trailing) }
                }
            }
            values.append(row)
        }
        for child in view.subviews { visit(child, hidden: invisible) }
    }
    visit(bar, hidden: false)
    r.record(key + ".labels", values.map { row in
        row.filter { ["text", "size", "hidden", "centered", "clipped", "fitsMeasuredWidth"].contains($0.key) }
    })
    if !values.isEmpty {
        r.record(key + ".layout", values.map { row in
            row.filter { !["text", "size", "hidden", "centered", "clipped", "fitsMeasuredWidth"].contains($0.key) }
        }, as: .geometry)
    }
}

@MainActor
func probe_UIKit_UINavigationController_back_unknown_layout_negative(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    guard let candidate = UINavigationItem.BackButtonDisplayMode(rawValue: -1) else {
        r.record("constructed", false)
        return
    }
    r.record("constructed", true)
    a.navigationItem.backButtonDisplayMode = candidate
    r.record("stored", a.navigationItem.backButtonDisplayMode.rawValue)
    a.navigationItem.backButtonTitle = "Previous"
    let b = UIViewController()
    b.title = "Chapter"

    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    labels(r, "shown", nav.navigationBar)
}
