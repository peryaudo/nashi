// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_add_forKey(_ r: Recorder) {
    let _: (CALayer, CAAnimation, String?) -> Void = { $0.add($1, forKey: $2) }
    r.record("compiled", true)
}
