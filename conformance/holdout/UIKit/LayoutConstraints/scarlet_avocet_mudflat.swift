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
func probe_UIKit_LayoutConstraints_scarlet_avocet_mudflat(_ r: Recorder) {
    final class InsetView: UIView {
        override var alignmentRectInsets: UIEdgeInsets { UIEdgeInsets(top: -4, left: 3, bottom: 2, right: -6) }
    }
    let root = stage(200, 200)
    let a = InsetView(frame: .zero)
    a.translatesAutoresizingMaskIntoConstraints = false
    root.addSubview(a)
    NSLayoutConstraint.activate([
        a.leftAnchor.constraint(equalTo: root.leftAnchor),
        a.rightAnchor.constraint(equalTo: root.rightAnchor),
        a.topAnchor.constraint(equalTo: root.topAnchor, constant: 20),
        a.heightAnchor.constraint(equalToConstant: 30)])
    root.layoutIfNeeded()
    r.record("frame", a.frame)
    r.record("aligned", a.alignmentRect(forFrame: a.frame))
    r.record("back", a.frame(forAlignmentRect: a.alignmentRect(forFrame: a.frame)))
}
