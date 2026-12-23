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
func probe_UIKit_LayoutConstraints_drifting_lantern_meadow(_ r: Recorder) {
    let root = stage(260, 180)
    let a = box(root)
    let guide = UILayoutGuide()
    root.addLayoutGuide(guide)
    let right = guide.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -22)
    NSLayoutConstraint.activate([right,
        guide.topAnchor.constraint(equalTo: root.topAnchor, constant: 33),
        guide.widthAnchor.constraint(equalToConstant: 44),
        guide.heightAnchor.constraint(equalToConstant: 55),
        a.leftAnchor.constraint(equalTo: guide.leftAnchor),
        a.topAnchor.constraint(equalTo: guide.bottomAnchor, constant: 3),
        a.widthAnchor.constraint(equalTo: guide.widthAnchor),
        a.heightAnchor.constraint(equalToConstant: 11)])
    r.record("early", [a.frame, guide.layoutFrame])
    root.layoutIfNeeded()
    r.record("first", [a.frame, guide.layoutFrame])
    right.constant = -100
    r.record("changed", [a.frame, guide.layoutFrame])
    root.layoutIfNeeded()
    r.record("second", [a.frame, guide.layoutFrame])
    root.frame = CGRect(x: 0, y: 0, width: 400, height: 180)
    root.layoutIfNeeded()
    r.record("resized", [a.frame, guide.layoutFrame])
}
