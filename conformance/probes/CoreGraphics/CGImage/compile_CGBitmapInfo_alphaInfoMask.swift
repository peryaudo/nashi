// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGBitmapInfo_alphaInfoMask(_ r: Recorder) {
    let _: CGBitmapInfo = CGBitmapInfo.alphaInfoMask
    r.record("compiles", true)
}
