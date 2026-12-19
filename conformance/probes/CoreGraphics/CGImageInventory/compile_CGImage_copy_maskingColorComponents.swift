// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_copy_maskingColorComponents(_ r: Recorder) {
    let _: (CGImage, [CGFloat]) -> CGImage? = { $0.copy(maskingColorComponents: $1) }
    r.record("compiles", true)
}
