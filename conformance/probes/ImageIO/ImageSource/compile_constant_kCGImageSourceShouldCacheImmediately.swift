// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImageSourceShouldCacheImmediately.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImageSourceShouldCacheImmediately(_ r: Recorder) {
    let _: CFString = kCGImageSourceShouldCacheImmediately
    r.record("compiled", true)
}
