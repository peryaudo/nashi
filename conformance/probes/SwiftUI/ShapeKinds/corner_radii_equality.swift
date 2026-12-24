// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_ShapeKinds_corner_radii_equality(_ r: Recorder) {
    let base = RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4)
    let others = [base,
        RectangleCornerRadii(topLeading: 9, bottomLeading: 2, bottomTrailing: 3, topTrailing: 4),
        RectangleCornerRadii(topLeading: 1, bottomLeading: 9, bottomTrailing: 3, topTrailing: 4),
        RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 9, topTrailing: 4),
        RectangleCornerRadii(topLeading: 1, bottomLeading: 2, bottomTrailing: 3, topTrailing: 9)]
    r.record("equal", others.map { base == $0 })
    r.record("unequal", others.map { base != $0 })
}
