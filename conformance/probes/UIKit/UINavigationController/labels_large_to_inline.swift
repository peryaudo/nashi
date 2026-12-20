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
func probe_UIKit_UINavigationController_labels_large_to_inline(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    nav.navigationBar.prefersLargeTitles = true
    a.navigationItem.largeTitleDisplayMode = .always
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    b.navigationItem.largeTitleDisplayMode = .never
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    labels(r, "large", nav.navigationBar)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    labels(r, "inline", nav.navigationBar)
}
