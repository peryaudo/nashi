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
func probe_UIKit_LayoutConstraints_centering_an_odd_size(_ r: Recorder) {
    let root = stage(100, 100)
    let a = box(root)
    NSLayoutConstraint.activate([
        a.centerXAnchor.constraint(equalTo: root.centerXAnchor),
        a.centerYAnchor.constraint(equalTo: root.centerYAnchor),
        a.widthAnchor.constraint(equalToConstant: 33),
        a.heightAnchor.constraint(equalToConstant: 15.5)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("center", a.center)
}
