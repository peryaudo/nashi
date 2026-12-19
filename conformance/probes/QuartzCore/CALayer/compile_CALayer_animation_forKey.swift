// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_animation_forKey(_ r: Recorder) {
    let _: (CALayer, String) -> CAAnimation? = { $0.animation(forKey: $1) }
    r.record("compiled", true)
}
