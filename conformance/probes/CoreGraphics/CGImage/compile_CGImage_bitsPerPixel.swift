// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_bitsPerPixel(_ r: Recorder) {
    let _: (CGImage) -> Int = { $0.bitsPerPixel }
    r.record("compiles", true)
}
