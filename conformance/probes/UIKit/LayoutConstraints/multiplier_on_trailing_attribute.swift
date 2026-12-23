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
func probe_UIKit_LayoutConstraints_multiplier_on_trailing_attribute(_ r: Recorder) {
    let root = stage(300, 300)
    let a = box(root)
    let c = NSLayoutConstraint(item: a, attribute: .trailing, relatedBy: .equal, toItem: root,
                               attribute: .trailing, multiplier: 0.75, constant: -5)
    NSLayoutConstraint.activate([c,
        a.widthAnchor.constraint(equalToConstant: 40),
        a.topAnchor.constraint(equalTo: root.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 40)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
}
