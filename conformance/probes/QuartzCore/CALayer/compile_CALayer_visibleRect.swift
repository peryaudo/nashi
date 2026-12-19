// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_visibleRect(_ r: Recorder) {
    let _: (CALayer) -> CGRect = { $0.visibleRect }
    r.record("compiled", true)
}
