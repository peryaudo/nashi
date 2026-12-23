// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func stage(_ width: CGFloat, _ height: CGFloat) -> UIView {
    return UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
}

@MainActor
func probe_UIKit_LayoutConstraints_alignment_insets_under_constraints(_ r: Recorder) {
    final class InsetView: UIView {
        override var alignmentRectInsets: UIEdgeInsets { UIEdgeInsets(top: 5, left: 10, bottom: 15, right: 20) }
        override var intrinsicContentSize: CGSize { CGSize(width: 60, height: 40) }
    }
    let root = stage(300, 300)
    let pinned = InsetView(frame: .zero)
    let intrinsic = InsetView(frame: .zero)
    for v in [pinned, intrinsic] {
        v.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(v)
    }
    NSLayoutConstraint.activate([
        pinned.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 50),
        pinned.topAnchor.constraint(equalTo: root.topAnchor, constant: 60),
        pinned.widthAnchor.constraint(equalToConstant: 100),
        pinned.heightAnchor.constraint(equalToConstant: 80),
        intrinsic.leftAnchor.constraint(equalTo: root.leftAnchor, constant: 50),
        intrinsic.topAnchor.constraint(equalTo: root.topAnchor, constant: 200)])
    root.layoutIfNeeded()
    r.record("pinned", pinned.frame)
    r.record("intrinsic", intrinsic.frame)
}
