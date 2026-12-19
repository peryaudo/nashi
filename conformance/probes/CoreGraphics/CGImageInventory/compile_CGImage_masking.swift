// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_masking(_ r: Recorder) {
    let _: (CGImage, CGImage) -> CGImage? = { $0.masking($1) }
    r.record("compiles", true)
}
