// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceCreateThumbnailFromImageAlways.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceCreateThumbnailFromImageAlways(_ r: Recorder) {
    let _: CFString = kCGImageSourceCreateThumbnailFromImageAlways
    r.record("compiled", true)
}
