// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyGIFFrameInfoArray.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyGIFFrameInfoArray(_ r: Recorder) {
    let _: CFString = kCGImagePropertyGIFFrameInfoArray
    r.record("compiled", true)
}
