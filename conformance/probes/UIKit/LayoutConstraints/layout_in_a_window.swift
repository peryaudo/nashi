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
private func pin(_ view: UIView, _ parent: UIView, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) {
    NSLayoutConstraint.activate([
        view.leftAnchor.constraint(equalTo: parent.leftAnchor, constant: x),
        view.topAnchor.constraint(equalTo: parent.topAnchor, constant: y),
        view.widthAnchor.constraint(equalToConstant: w),
        view.heightAnchor.constraint(equalToConstant: h)
    ])
}

@MainActor
func probe_UIKit_LayoutConstraints_layout_in_a_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    defer { window.isHidden = true }
    let root = stage(200, 200)
    window.addSubview(root)
    window.isHidden = false
    let a = box(root)
    pin(a, root, 10, 20, 30, 40)
    r.record("activated", a.frame)
    root.layoutIfNeeded()
    r.record("laidOut", a.frame)
}
