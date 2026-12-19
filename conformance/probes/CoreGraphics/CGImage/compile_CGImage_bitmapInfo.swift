// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_bitmapInfo(_ r: Recorder) {
    let _: (CGImage) -> CGBitmapInfo = { $0.bitmapInfo }
    r.record("compiles", true)
}
