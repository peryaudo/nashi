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
func probe_UIKit_LayoutConstraints_lower_bound_with_optional_equality(_ r: Recorder) {
    let root = stage(300, 300)
    var frames: [CGRect] = []
    var views: [UIView] = []
    for (i, wish) in [CGFloat(20), 80, 150].enumerated() {
        let v = box(root)
        let equal = v.widthAnchor.constraint(equalToConstant: wish)
        equal.priority = .defaultHigh
        NSLayoutConstraint.activate([equal,
            v.widthAnchor.constraint(greaterThanOrEqualToConstant: 80),
            v.leftAnchor.constraint(equalTo: root.leftAnchor),
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(i * 20)),
            v.heightAnchor.constraint(equalToConstant: 10)])
        views.append(v)
    }
    root.layoutIfNeeded()
    for v in views { frames.append(v.frame) }
    r.record("frames", frames)
}
