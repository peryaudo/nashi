// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_attribute_raw_values(_ r: Recorder) {
    let cases: [(String, NSLayoutConstraint.Attribute)] = [
        ("left", .left), ("right", .right), ("top", .top), ("bottom", .bottom), ("leading", .leading),
        ("trailing", .trailing), ("width", .width), ("height", .height), ("centerX", .centerX),
        ("centerY", .centerY), ("lastBaseline", .lastBaseline), ("firstBaseline", .firstBaseline),
        ("leftMargin", .leftMargin), ("rightMargin", .rightMargin), ("topMargin", .topMargin),
        ("bottomMargin", .bottomMargin), ("leadingMargin", .leadingMargin),
        ("trailingMargin", .trailingMargin), ("centerXWithinMargins", .centerXWithinMargins),
        ("centerYWithinMargins", .centerYWithinMargins), ("notAnAttribute", .notAnAttribute)
    ]
    for (name, value) in cases { r.record(name, value.rawValue) }
    r.record("below", NSLayoutConstraint.Attribute(rawValue: -1) == nil)
    r.record("above", NSLayoutConstraint.Attribute(rawValue: 21) == nil)
    r.record("zeroIsNil", NSLayoutConstraint.Attribute(rawValue: 0) == nil)
}
