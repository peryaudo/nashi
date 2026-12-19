// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyJFIFIsProgressive.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyJFIFIsProgressive(_ r: Recorder) {
    let _: CFString = kCGImagePropertyJFIFIsProgressive
    r.record("compiled", true)
}
