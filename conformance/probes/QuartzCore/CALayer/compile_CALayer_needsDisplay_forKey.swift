// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_needsDisplay_forKey(_ r: Recorder) {
    let _: (String) -> Bool = { CALayer.needsDisplay(forKey: $0) }
    r.record("compiled", true)
}
