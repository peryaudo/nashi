// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceThumbnailMaxPixelSize.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceThumbnailMaxPixelSize(_ r: Recorder) {
    let _: CFString = kCGImageSourceThumbnailMaxPixelSize
    r.record("compiled", true)
}
