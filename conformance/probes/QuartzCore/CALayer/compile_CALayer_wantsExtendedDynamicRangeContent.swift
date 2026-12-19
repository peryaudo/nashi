// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_wantsExtendedDynamicRangeContent(_ r: Recorder) {
    if #available(iOS 17.0, *) {
        let _: (CALayer) -> Bool = { $0.wantsExtendedDynamicRangeContent }
        let _: (CALayer, Bool) -> Void = { $0.wantsExtendedDynamicRangeContent = $1 }
    }
    r.record("compiled", true)
}
