// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_action_forKey(_ r: Recorder) {
    let _: (CALayer, String) -> (any CAAction)? = { $0.action(forKey: $1) }
    r.record("compiled", true)
}
