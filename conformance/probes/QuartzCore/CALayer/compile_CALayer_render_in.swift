// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import QuartzCore
import ProbeKit

func probe_QuartzCore_CALayer_compile_CALayer_render_in(_ r: Recorder) {
    let _: (CALayer, CGContext) -> Void = { $0.render(in: $1) }
    r.record("compiled", true)
}
