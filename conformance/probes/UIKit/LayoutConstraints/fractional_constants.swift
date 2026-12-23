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
func probe_UIKit_LayoutConstraints_fractional_constants(_ r: Recorder) {
    let root = stage(100, 100)
    var frames: [CGRect] = []
    var views: [UIView] = []
    for (i, value) in [CGFloat(0.1), -0.5, 0.25, 0.75, 1.0 / 3.0].enumerated() {
        let v = box(root)
        NSLayoutConstraint.activate([
            v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: value),
            v.topAnchor.constraint(equalTo: root.topAnchor, constant: CGFloat(i * 10) + value),
            v.widthAnchor.constraint(equalToConstant: 10 + value),
            v.heightAnchor.constraint(equalToConstant: 5 + value)])
        views.append(v)
    }
    root.layoutIfNeeded()
    for v in views { frames.append(v.frame) }
    r.record("frames", frames)
}
