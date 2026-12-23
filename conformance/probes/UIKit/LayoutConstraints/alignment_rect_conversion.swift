// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func values(_ insets: UIEdgeInsets) -> [Double] {
    return [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
func probe_UIKit_LayoutConstraints_alignment_rect_conversion(_ r: Recorder) {
    final class InsetView: UIView {
        override var alignmentRectInsets: UIEdgeInsets { UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4) }
    }
    let view = InsetView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    let plain = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    let input = CGRect(x: 30, y: 40, width: 70, height: 80)
    r.record("toAlignment", view.alignmentRect(forFrame: input))
    r.record("toFrame", view.frame(forAlignmentRect: input))
    r.record("plainAlignment", plain.alignmentRect(forFrame: input))
    r.record("plainInsets", values(plain.alignmentRectInsets))
}
