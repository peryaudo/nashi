// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_type_CALayer(_ r: Recorder) {
    let _: NSObject.Type = CALayer.self
    r.record("compiled", true)
}
