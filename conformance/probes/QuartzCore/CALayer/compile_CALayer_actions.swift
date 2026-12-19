// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_actions(_ r: Recorder) {
    let _: (CALayer) -> [String : any CAAction]? = { $0.actions }
    let _: (CALayer, [String : any CAAction]?) -> Void = { $0.actions = $1 }
    r.record("compiled", true)
}
