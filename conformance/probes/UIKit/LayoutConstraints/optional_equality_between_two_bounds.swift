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
func probe_UIKit_LayoutConstraints_optional_equality_between_two_bounds(_ r: Recorder) {
    let root = stage(300, 300)
    var views: [UIView] = []
    for (i, wish) in [CGFloat(10), 75, 250].enumerated() {
        let v = box(root)
        let middle = v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: wish)
        middle.priority = UILayoutPriority(400)
        NSLayoutConstraint.activate([middle,
            v.leftAnchor.constraint(greaterThanOrEqualTo: root.leftAnchor, constant: 50),
            v.leftAnchor.constraint(lessThanOrEqualTo: root.leftAnchor, constant: 120),
            v.widthAnchor.constraint(equalToConstant: 10),
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(i * 20)),
            v.heightAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    root.layoutIfNeeded()
    r.record("frames", views.map { $0.frame })
}
