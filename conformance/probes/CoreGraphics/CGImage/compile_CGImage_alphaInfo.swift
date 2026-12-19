// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_alphaInfo(_ r: Recorder) {
    let _: (CGImage) -> CGImageAlphaInfo = { $0.alphaInfo }
    r.record("compiles", true)
}
