// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_defaultValue_forKey(_ r: Recorder) {
    let _: (String) -> Any? = { CALayer.defaultValue(forKey: $0) }
    r.record("compiled", true)
}
