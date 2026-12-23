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
func probe_UIKit_LayoutConstraints_size_multiplier_of_superview(_ r: Recorder) {
    let root = stage(300, 200)
    let a = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.widthAnchor.constraint(equalTo: root.widthAnchor, multiplier: 0.25, constant: 8),
        a.heightAnchor.constraint(equalTo: root.heightAnchor, multiplier: 1.5, constant: -20)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
}
