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
func probe_UIKit_LayoutConstraints_equal_spacer_guides(_ r: Recorder) {
    let root = stage(310, 100)
    let a = box(root)
    let b = box(root)
    let c = box(root)
    let g1 = UILayoutGuide()
    let g2 = UILayoutGuide()
    root.addLayoutGuide(g1)
    root.addLayoutGuide(g2)
    for v in [a, b, c] {
        NSLayoutConstraint.activate([
            v.widthAnchor.constraint(equalToConstant: 50),
            v.heightAnchor.constraint(equalToConstant: 20),
            v.topAnchor.constraint(equalTo: root.topAnchor)])
    }
    for g in [g1, g2] {
        NSLayoutConstraint.activate([
            g.topAnchor.constraint(equalTo: root.topAnchor),
            g.heightAnchor.constraint(equalToConstant: 5)])
    }
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        g1.leftAnchor.constraint(equalTo: a.rightAnchor),
        b.leftAnchor.constraint(equalTo: g1.rightAnchor),
        g2.leftAnchor.constraint(equalTo: b.rightAnchor),
        c.leftAnchor.constraint(equalTo: g2.rightAnchor),
        c.rightAnchor.constraint(equalTo: root.rightAnchor),
        g1.widthAnchor.constraint(equalTo: g2.widthAnchor)])
    root.layoutIfNeeded()
    r.record("views", [a.frame, b.frame, c.frame])
    r.record("guides", [g1.layoutFrame, g2.layoutFrame])
}
