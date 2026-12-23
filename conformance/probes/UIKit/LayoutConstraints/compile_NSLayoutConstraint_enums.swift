// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutConstraint_enums(_ r: Recorder) {
    let relations: [NSLayoutConstraint.Relation] = [.lessThanOrEqual, .equal, .greaterThanOrEqual]
    let attributes: [NSLayoutConstraint.Attribute] = [
        .left, .right, .top, .bottom, .leading, .trailing, .width, .height, .centerX, .centerY,
        .lastBaseline, .firstBaseline, .leftMargin, .rightMargin, .topMargin, .bottomMargin,
        .leadingMargin, .trailingMargin, .centerXWithinMargins, .centerYWithinMargins, .notAnAttribute
    ]
    let axes: [NSLayoutConstraint.Axis] = [.horizontal, .vertical]
    _ = { (raw: Int) in
        let _: NSLayoutConstraint.Relation? = NSLayoutConstraint.Relation(rawValue: raw)
        let _: NSLayoutConstraint.Attribute? = NSLayoutConstraint.Attribute(rawValue: raw)
        let _: NSLayoutConstraint.Axis? = NSLayoutConstraint.Axis(rawValue: raw)
    }
    let _: [Int] = relations.map { $0.rawValue } + attributes.map { $0.rawValue } + axes.map { $0.rawValue }
    r.record("compiled", true)
}
