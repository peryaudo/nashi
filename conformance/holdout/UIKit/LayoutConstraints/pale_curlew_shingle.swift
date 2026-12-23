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
func probe_UIKit_LayoutConstraints_pale_curlew_shingle(_ r: Recorder) {
    let root = stage(261, 90)
    let a = box(root)
    let b = box(root)
    let lead = UILayoutGuide()
    let tail = UILayoutGuide()
    root.addLayoutGuide(lead)
    root.addLayoutGuide(tail)
    NSLayoutConstraint.activate([
        lead.leftAnchor.constraint(equalTo: root.leftAnchor),
        lead.rightAnchor.constraint(equalTo: a.leftAnchor),
        a.rightAnchor.constraint(equalTo: b.leftAnchor, constant: -6),
        tail.leftAnchor.constraint(equalTo: b.rightAnchor),
        tail.rightAnchor.constraint(equalTo: root.rightAnchor),
        tail.widthAnchor.constraint(equalTo: lead.widthAnchor, multiplier: 2),
        a.widthAnchor.constraint(equalToConstant: 45),
        b.widthAnchor.constraint(equalToConstant: 30),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        b.topAnchor.constraint(equalTo: root.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 9),
        b.heightAnchor.constraint(equalToConstant: 9),
        lead.topAnchor.constraint(equalTo: root.topAnchor),
        tail.topAnchor.constraint(equalTo: root.topAnchor),
        lead.heightAnchor.constraint(equalToConstant: 2),
        tail.heightAnchor.constraint(equalToConstant: 2)])
    root.layoutIfNeeded()
    r.record("views", [a.frame, b.frame])
    r.record("guides", [lead.layoutFrame, tail.layoutFrame])
}
