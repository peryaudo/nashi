// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_defaultAction_forKey(_ r: Recorder) {
    let _: (String) -> (any CAAction)? = { CALayer.defaultAction(forKey: $0) }
    r.record("compiled", true)
}
