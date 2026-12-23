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
func probe_UIKit_LayoutConstraints_baselines_of_a_plain_view(_ r: Recorder) {
    let root = stage(300, 300)
    let first = box(root)
    let last = box(root)
    let both = box(root)
    for (i, v) in [first, last, both].enumerated() {
        NSLayoutConstraint.activate([
            v.leftAnchor.constraint(equalTo: root.leftAnchor, constant: CGFloat(i * 50)),
            v.widthAnchor.constraint(equalToConstant: 10),
            v.heightAnchor.constraint(equalToConstant: 30)])
    }
    NSLayoutConstraint.activate([
        first.firstBaselineAnchor.constraint(equalTo: root.topAnchor, constant: 100),
        last.lastBaselineAnchor.constraint(equalTo: root.topAnchor, constant: 100),
        both.topAnchor.constraint(equalTo: first.lastBaselineAnchor, constant: 1)])
    root.layoutIfNeeded()
    r.record("first", first.frame)
    r.record("last", last.frame)
    r.record("below", both.frame)
}
