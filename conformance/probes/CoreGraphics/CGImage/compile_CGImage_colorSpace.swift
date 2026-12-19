// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_colorSpace(_ r: Recorder) {
    let _: (CGImage) -> CGColorSpace? = { $0.colorSpace }
    r.record("compiles", true)
}
