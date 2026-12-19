// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGBitmapInfo_byteOrderDefault(_ r: Recorder) {
    let _: CGBitmapInfo = CGBitmapInfo.byteOrderDefault
    r.record("compiles", true)
}
