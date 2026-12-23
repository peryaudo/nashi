// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_relation_and_axis_raw_values(_ r: Recorder) {
    r.record("relations", [NSLayoutConstraint.Relation.lessThanOrEqual.rawValue,
                           NSLayoutConstraint.Relation.equal.rawValue,
                           NSLayoutConstraint.Relation.greaterThanOrEqual.rawValue])
    r.record("axes", [NSLayoutConstraint.Axis.horizontal.rawValue, NSLayoutConstraint.Axis.vertical.rawValue])
    r.record("relationOutside", [-2, -1, 0, 1, 2].map { NSLayoutConstraint.Relation(rawValue: $0) == nil })
    r.record("axisOutside", [-1, 0, 1, 2].map { NSLayoutConstraint.Axis(rawValue: $0) == nil })
}
