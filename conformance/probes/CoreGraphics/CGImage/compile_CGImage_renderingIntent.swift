// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_renderingIntent(_ r: Recorder) {
    let _: (CGImage) -> CGColorRenderingIntent = { $0.renderingIntent }
    r.record("compiles", true)
}
