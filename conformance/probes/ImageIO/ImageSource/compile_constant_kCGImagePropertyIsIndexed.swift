// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyIsIndexed.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyIsIndexed(_ r: Recorder) {
    let _: CFString = kCGImagePropertyIsIndexed
    r.record("compiled", true)
}
