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
func probe_UIKit_LayoutConstraints_system_spacing_between_siblings(_ r: Recorder) {
    let root = stage(300, 300)
    var frames: [CGRect] = []
    var pairs: [(UIView, UIView)] = []
    for (i, m) in [CGFloat(1), 2].enumerated() {
        let a = box(root)
        let b = box(root)
        let below = box(root)
        pin(a, root, 10, CGFloat(i * 100), 20, 20)
        NSLayoutConstraint.activate([
            b.leadingAnchor.constraint(equalToSystemSpacingAfter: a.trailingAnchor, multiplier: m),
            b.topAnchor.constraint(equalTo: a.topAnchor),
            b.widthAnchor.constraint(equalToConstant: 20),
            b.heightAnchor.constraint(equalToConstant: 20),
            below.topAnchor.constraint(equalToSystemSpacingBelow: a.bottomAnchor, multiplier: m),
            below.leftAnchor.constraint(equalTo: a.leftAnchor),
            below.widthAnchor.constraint(equalToConstant: 20),
            below.heightAnchor.constraint(equalToConstant: 20)])
        pairs.append((b, below))
    }
    root.layoutIfNeeded()
    for pair in pairs { frames += [pair.0.frame, pair.1.frame] }
    r.record("frames", frames)
}
