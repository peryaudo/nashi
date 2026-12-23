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
func probe_UIKit_LayoutConstraints_indigo_lynx_foothill(_ r: Recorder) {
    let root = stage(280, 120)
    root.semanticContentAttribute = .forceRightToLeft
    let a = box(root)
    let b = box(root)
    NSLayoutConstraint.activate([
        a.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 8),
        a.trailingAnchor.constraint(equalTo: b.leadingAnchor, constant: -12),
        a.widthAnchor.constraint(equalToConstant: 90),
        b.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -3),
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 2),
        b.topAnchor.constraint(equalTo: a.topAnchor),
        a.heightAnchor.constraint(equalToConstant: 16),
        b.heightAnchor.constraint(equalTo: a.heightAnchor)])
    root.layoutIfNeeded()
    r.record("a", a.frame)
    r.record("b", b.frame)
}
