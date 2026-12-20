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
    func visit(_ view: UIView, hidden: Bool) {
        let invisible = hidden || view.isHidden || view.alpha == 0
        if let label = view as? UILabel {
            let frame = label.convert(label.bounds, to: bar)
            var row: [String: Any] = ["text": label.text as Any? ?? NSNull(),
                                      "size": Double(label.font?.pointSize ?? 0),
                                      "frame": rectValues(frame), "hidden": invisible]
            let available = bar.bounds.inset(by: bar.safeAreaInsets)
            row["availableFrame"] = rectValues(available)
            if let container = label.superview {
                row["containerFrame"] = rectValues(container.convert(container.bounds, to: bar))
            }
            row["leadingSpace"] = Double(frame.minX - available.minX)
            row["trailingSpace"] = Double(available.maxX - frame.maxX)
            row["centerOffset"] = Double(frame.midX - available.midX)
            if let font = label.font {
                let text = label.text ?? ""
                let measured = (text as NSString).size(withAttributes: [.font: font])
                row["fontMetrics"] = [Double(font.ascender), Double(font.descender), Double(font.lineHeight)]
                row["measuredSize"] = [Double(measured.width), Double(measured.height)]
                row["widthMinusMeasurement"] = Double(frame.width - measured.width)
                row["heightMinusMeasurement"] = Double(frame.height - measured.height)
            }
            values.append(row)
        }
        for child in view.subviews { visit(child, hidden: invisible) }
    }
    visit(bar, hidden: false)
    r.record(key, values)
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
