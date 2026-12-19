// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_name(_ r: Recorder) {
    let _: (CALayer) -> String? = { $0.name }
    let _: (CALayer, String?) -> Void = { $0.name = $1 }
    r.record("compiled", true)
}
