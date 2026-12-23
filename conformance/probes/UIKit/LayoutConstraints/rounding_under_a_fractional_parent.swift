// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
func probe_UIKit_LayoutConstraints_rounding_under_a_fractional_parent(_ r: Recorder) {
    func scenario(_ key: String, _ window: UIWindow?) {
        let root = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
        if let window {
            root.frame.origin = CGPoint(x: 20.25, y: 200.4)
            window.addSubview(root)
        }
        var parents: [UIView] = []
        var children: [UIView] = []
        for (i, shift) in [CGFloat(0.1), 0.25, 0.5, 0.75].enumerated() {
            let parent = UIView(frame: CGRect(x: 10 + shift, y: CGFloat(i * 60) + shift, width: 100, height: 50))
            root.addSubview(parent)
            let child = box(parent)
            NSLayoutConstraint.activate([
                child.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: 0.3),
                child.topAnchor.constraint(equalTo: parent.topAnchor, constant: 0.45),
                child.widthAnchor.constraint(equalToConstant: 100.0 / 3.0),
                child.heightAnchor.constraint(equalToConstant: 10.6)])
            parents.append(parent)
            children.append(child)
        }
        root.layoutIfNeeded()
        r.record(key + "parents", parents.map { $0.frame })
        r.record(key + "children", children.map { $0.frame })
        r.record(key + "inRoot", children.map { $0.convert($0.bounds, to: root) })
    }
    scenario("", nil)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    defer { window.isHidden = true }
    window.isHidden = false
    scenario("window_", window)
}
