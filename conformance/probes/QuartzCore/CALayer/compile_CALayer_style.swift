// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_style(_ r: Recorder) {
    let _: (CALayer) -> [AnyHashable : Any]? = { $0.style }
    let _: (CALayer, [AnyHashable : Any]?) -> Void = { $0.style = $1 }
    r.record("compiled", true)
}
