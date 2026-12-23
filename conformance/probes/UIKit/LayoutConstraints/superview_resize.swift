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
func probe_UIKit_LayoutConstraints_superview_resize(_ r: Recorder) {
    let root = stage(200, 200)
    let a = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 10),
        a.rightAnchor.constraint(equalTo: root.rightAnchor, constant: -10),
        a.topAnchor.constraint(equalTo: root.centerYAnchor),
        a.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -5)])
    root.layoutIfNeeded()
    r.record("first", a.frame)
    root.frame = CGRect(x: 0, y: 0, width: 320, height: 260)
    r.record("resized", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
