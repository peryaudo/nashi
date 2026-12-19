// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_kCGBitmapByteOrder32Host(_ r: Recorder) {
    let _: CGBitmapInfo = kCGBitmapByteOrder32Host
    r.record("compiles", true)
}
