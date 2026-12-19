// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceCreateThumbnailFromImageIfAbsent.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceCreateThumbnailFromImageIfAbsent(_ r: Recorder) {
    let _: CFString = kCGImageSourceCreateThumbnailFromImageIfAbsent
    r.record("compiled", true)
}
