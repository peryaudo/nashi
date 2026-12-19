// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_removeAnimation_forKey(_ r: Recorder) {
    let _: (CALayer, String) -> Void = { $0.removeAnimation(forKey: $1) }
    r.record("compiled", true)
}
