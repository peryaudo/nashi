// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_contents(_ r: Recorder) {
    let _: (CALayer) -> Any? = { $0.contents }
    let _: (CALayer, Any?) -> Void = { $0.contents = $1 }
    r.record("compiled", true)
}
