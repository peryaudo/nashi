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
func probe_UIKit_LayoutConstraints_upper_bound_with_optional_equality(_ r: Recorder) {
    let root = stage(300, 300)
    var views: [UIView] = []
    for (i, wish) in [CGFloat(30), 90, 200].enumerated() {
        let v = box(root)
        let equal = v.heightAnchor.constraint(equalToConstant: wish)
        equal.priority = .defaultLow
        NSLayoutConstraint.activate([equal,
            v.heightAnchor.constraint(lessThanOrEqualToConstant: 90),
            v.topAnchor.constraint(equalTo: root.topAnchor),
            v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: CGFloat(i * 20)),
            v.widthAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
