// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Animations_compile_scale_effect(_ r: Recorder) {
    let use = { (base: Color) in
        (base.scaleEffect(2), base.scaleEffect(2, anchor: .top), base.scaleEffect(x: 2), base.scaleEffect(y: 2),
         base.scaleEffect(x: 2, y: 3, anchor: UnitPoint(x: 0.2, y: 0.8)))
    }
    let points: () -> [UnitPoint] = {
        var made = UnitPoint()
        made.x = made.y + 1
        return [made, .zero, .center, .leading, .trailing, .top, .bottom, .topLeading, .topTrailing, .bottomLeading, .bottomTrailing]
    }
    let same = { (a: UnitPoint, b: UnitPoint) in (a == b, a.hashValue) }
    _ = (use, points, same)
    r.record("compiles", true)
}
