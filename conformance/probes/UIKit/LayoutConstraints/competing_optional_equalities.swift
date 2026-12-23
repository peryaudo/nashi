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
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_competing_optional_equalities(_ r: Recorder) {
    let root = stage(300, 300)
    var views: [UIView] = []
    let pairs: [(Float, Float)] = [(999, 998), (998, 999), (250, 249), (249, 250)]
    for (i, pair) in pairs.enumerated() {
        let v = box(root)
        let first = v.widthAnchor.constraint(equalToConstant: 40)
        let second = v.widthAnchor.constraint(equalToConstant: 100)
        first.priority = UILayoutPriority(pair.0)
        second.priority = UILayoutPriority(pair.1)
        NSLayoutConstraint.activate([first, second,
            v.leftAnchor.constraint(equalTo: root.leftAnchor),
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(i * 20)),
            v.heightAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
