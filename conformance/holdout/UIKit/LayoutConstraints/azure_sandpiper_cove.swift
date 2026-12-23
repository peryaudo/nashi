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
func probe_UIKit_LayoutConstraints_azure_sandpiper_cove(_ r: Recorder) {
    let root = stage(190, 190)
    let a = UIView(frame: CGRect(x: 40, y: 50, width: 20, height: 30))
    root.addSubview(a)
    let b = box(root)
    NSLayoutConstraint.activate([
        b.centerXAnchor.constraint(equalTo: a.centerXAnchor),
        b.topAnchor.constraint(equalTo: a.bottomAnchor, constant: 2),
        b.widthAnchor.constraint(equalTo: a.widthAnchor, multiplier: 3),
        b.heightAnchor.constraint(equalToConstant: 8)])
    b.transform = CGAffineTransform(translationX: 9, y: -4)
    root.layoutIfNeeded()
    r.record("frame", b.frame)
    r.record("center", b.center)
    r.record("translates", [a.translatesAutoresizingMaskIntoConstraints, b.translatesAutoresizingMaskIntoConstraints])
    b.frame = .zero
    root.setNeedsLayout()
    root.layoutIfNeeded()
    r.record("restored", b.frame)
}
