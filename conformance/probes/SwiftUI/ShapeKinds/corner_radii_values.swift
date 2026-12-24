// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_corner_radii_values(_ r: Recorder) {
    func radii(_ value: RectangleCornerRadii) -> [Double] {
        [Double(value.topLeading), Double(value.bottomLeading), Double(value.bottomTrailing), Double(value.topTrailing)]
    }
    var value = RectangleCornerRadii()
    r.record("defaults", radii(value))
    value.topLeading = 1.5
    value.bottomTrailing = -3
    r.record("changed", radii(value))
    r.record("named", radii(RectangleCornerRadii(topLeading: 11, bottomLeading: 12, bottomTrailing: 13, topTrailing: 14)))
}
