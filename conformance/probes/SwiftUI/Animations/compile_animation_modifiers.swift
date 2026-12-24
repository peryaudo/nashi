// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Animations_compile_animation_modifiers(_ r: Recorder) {
    let modified: () -> [Animation] = {
        [Animation.linear.speed(2), Animation.linear.repeatCount(2), Animation.linear.repeatCount(2, autoreverses: false),
         Animation.linear.repeatForever(), Animation.linear.repeatForever(autoreverses: false)]
    }
    let applied = { (base: Color, number: Int) in
        (base.animation(.linear, value: number), base.animation(nil, value: "text"))
    }
    _ = (modified, applied)
    r.record("compiles", true)
}
