// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceGetTypeID().
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceGetTypeID(_ r: Recorder) {
    let _: () -> CFTypeID = CGImageSourceGetTypeID()
    r.record("compiled", true)
}
