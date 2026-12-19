// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceShouldCache.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceShouldCache(_ r: Recorder) {
    let _: CFString = kCGImageSourceShouldCache
    r.record("compiled", true)
}
