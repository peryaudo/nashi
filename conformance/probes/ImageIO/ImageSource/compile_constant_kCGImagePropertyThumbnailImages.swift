// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyThumbnailImages.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyThumbnailImages(_ r: Recorder) {
    let _: CFString = kCGImagePropertyThumbnailImages
    r.record("compiled", true)
}
