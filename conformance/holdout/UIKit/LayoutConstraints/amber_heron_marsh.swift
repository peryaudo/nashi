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
func probe_UIKit_LayoutConstraints_amber_heron_marsh(_ r: Recorder) {
    let values: [Float] = [1, 1000, 250.25, 2000]
    r.record("kept", values.map { Double(UILayoutPriority($0).rawValue) })
    r.record("sorted", [UILayoutPriority.required, .defaultLow, .fittingSizeLevel, .defaultHigh,
                        .sceneSizeStayPut].sorted().map { Double($0.rawValue) })
    r.record("back", [NSLayoutConstraint.Attribute.height, .leading, .centerY].map {
        NSLayoutConstraint.Attribute(rawValue: $0.rawValue) == $0 })
    r.record("options", NSLayoutConstraint.FormatOptions([.alignAllCenterY, .directionRightToLeft]).rawValue)
}
