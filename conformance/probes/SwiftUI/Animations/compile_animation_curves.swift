// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Animations_compile_animation_curves(_ r: Recorder) {
    let curves: [Animation] = [.easeIn, .easeIn(duration: 1), .easeOut, .easeOut(duration: 1), .easeInOut,
                               .timingCurve(0, 0, 1, 1), .timingCurve(0, 0, 1, 1, duration: 2)]
    _ = curves
    r.record("compiles", true)
}
