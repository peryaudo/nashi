// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Gradients_compile_unit_point_members(_ r: Recorder) {
    let reference = {
        var point = UnitPoint()
        point = UnitPoint(x: 0.25, y: 0.75)
        point.x = 1
        point.y = 2
        let _: CGFloat = point.x
        let _: CGFloat = point.y
        let _: [UnitPoint] = [.zero, .topLeading, .top, .topTrailing, .leading, .center,
                              .trailing, .bottomLeading, .bottom, .bottomTrailing, point]
    }
    _ = reference
    r.record("compiles", true)
}
