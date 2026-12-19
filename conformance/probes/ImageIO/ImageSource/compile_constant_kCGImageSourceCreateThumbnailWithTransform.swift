// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceCreateThumbnailWithTransform.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceCreateThumbnailWithTransform(_ r: Recorder) {
    let _: CFString = kCGImageSourceCreateThumbnailWithTransform
    r.record("compiled", true)
}
