// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_copy_colorSpace(_ r: Recorder) {
    let _: (CGImage, CGColorSpace) -> CGImage? = { $0.copy(colorSpace: $1) }
    r.record("compiles", true)
}
