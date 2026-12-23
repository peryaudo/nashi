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
func probe_UIKit_LayoutConstraints_three_equal_thirds(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    let b = box(root)
    let c = box(root)
    for v in [a, b, c] {
        NSLayoutConstraint.activate([
            v.topAnchor.constraint(equalTo: root.topAnchor),
            v.heightAnchor.constraint(equalToConstant: 10)])
    }
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        b.leftAnchor.constraint(equalTo: a.rightAnchor),
        c.leftAnchor.constraint(equalTo: b.rightAnchor),
        c.rightAnchor.constraint(equalTo: root.rightAnchor),
        b.widthAnchor.constraint(equalTo: a.widthAnchor),
        c.widthAnchor.constraint(equalTo: a.widthAnchor)])
    root.layoutIfNeeded()
    r.record("frames", [a.frame, b.frame, c.frame])
    r.record("scale", Double(root.traitCollection.displayScale))
}
