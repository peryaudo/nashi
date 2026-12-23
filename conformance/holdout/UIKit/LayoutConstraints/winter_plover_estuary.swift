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
func probe_UIKit_LayoutConstraints_winter_plover_estuary(_ r: Recorder) {
    let root = stage(101, 77)
    let a = box(root)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 0.2),
        a.widthAnchor.constraint(equalTo: root.widthAnchor, multiplier: 1.0 / 7.0),
        a.centerYAnchor.constraint(equalTo: root.centerYAnchor),
        a.heightAnchor.constraint(equalToConstant: 21),
        b.centerXAnchor.constraint(equalTo: root.centerXAnchor, constant: 0.3),
        b.widthAnchor.constraint(equalToConstant: 12.7),
        b.topAnchor.constraint(equalTo: root.topAnchor, constant: -1.4),
        b.heightAnchor.constraint(equalTo: root.heightAnchor, multiplier: 1.0 / 9.0)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
