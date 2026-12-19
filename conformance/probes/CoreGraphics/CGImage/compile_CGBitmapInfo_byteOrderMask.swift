// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGBitmapInfo_byteOrderMask(_ r: Recorder) {
    let _: CGBitmapInfo = CGBitmapInfo.byteOrderMask
    r.record("compiles", true)
}
