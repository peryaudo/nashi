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
            values.append(["text": label.text as Any? ?? NSNull(), "size": Double(label.font?.pointSize ?? 0),
                           "frame": rectValues(label.convert(label.bounds, to: bar)), "hidden": invisible])
        }
        for child in view.subviews { visit(child, hidden: invisible) }
    }
    visit(bar, hidden: false)
    r.record(key, values)
}

@MainActor
func probe_UIKit_UINavigationController_ivory_mountain_stream(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Shelf"
    let nav = UINavigationController(rootViewController: a)

    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    labels(r, "initial", nav.navigationBar)
    a.navigationItem.title = "Sections"
    labels(r, "itemReturn", nav.navigationBar)
    nav.view.layoutIfNeeded()
    labels(r, "itemLayout", nav.navigationBar)
    a.title = "Introduction"
    labels(r, "controllerReturn", nav.navigationBar)
    nav.view.layoutIfNeeded()
    labels(r, "controllerLayout", nav.navigationBar)
}
