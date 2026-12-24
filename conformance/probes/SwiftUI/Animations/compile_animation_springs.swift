// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Animations_compile_animation_springs(_ r: Recorder) {
    let springs: () -> [Animation] = {
        [.spring, .spring(), .spring(response: 1, dampingFraction: 1, blendDuration: 0),
         .spring(duration: 1, bounce: 0, blendDuration: 0),
         .interactiveSpring, .interactiveSpring(), .interactiveSpring(response: 1, dampingFraction: 1, blendDuration: 0),
         .interactiveSpring(duration: 1, extraBounce: 0, blendDuration: 0),
         .interpolatingSpring, .interpolatingSpring(duration: 1, bounce: 0, initialVelocity: 0),
         .interpolatingSpring(stiffness: 1, damping: 1), .interpolatingSpring(mass: 1, stiffness: 1, damping: 1, initialVelocity: 0),
         .bouncy, .bouncy(duration: 1, extraBounce: 0), .smooth, .smooth(duration: 1, extraBounce: 0),
         .snappy, .snappy(duration: 1, extraBounce: 0)]
    }
    _ = springs
    r.record("compiles", true)
}
