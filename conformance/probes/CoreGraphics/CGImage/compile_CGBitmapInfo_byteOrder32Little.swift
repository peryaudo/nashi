// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGBitmapInfo_byteOrder32Little(_ r: Recorder) {
    let _: CGBitmapInfo = CGBitmapInfo.byteOrder32Little
    r.record("compiles", true)
}
