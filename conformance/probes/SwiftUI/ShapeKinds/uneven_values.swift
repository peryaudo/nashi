// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_uneven_values(_ r: Recorder) {
    var shape = UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 9)
    func radii(_ value: RectangleCornerRadii) -> [Double] {
        [Double(value.topLeading), Double(value.bottomLeading), Double(value.bottomTrailing), Double(value.topTrailing)]
    }
    r.record("initial", radii(shape.cornerRadii))
    r.record("initialContinuous", shape.style == .continuous)
    shape.cornerRadii.bottomLeading = -4
    shape.style = .circular
    r.record("changed", radii(shape.cornerRadii))
    r.record("changedCircular", shape.style == .circular)
    shape.cornerRadii = RectangleCornerRadii(bottomTrailing: 500)
    r.record("replaced", radii(shape.cornerRadii))
}
