// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImageInventory_compile_CGImage_copy_contentAverageLightLevel(_ r: Recorder) {
    if #available(iOS 26.0, macOS 26.0, *) {
        let _: (CGImage, Float) -> CGImage? = { $0.copy(contentAverageLightLevel: $1) }
    }
    r.record("compiles", true)
}
