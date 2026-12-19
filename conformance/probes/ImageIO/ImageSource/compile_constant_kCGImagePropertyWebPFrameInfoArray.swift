// SPDX-License-Identifier: Apache-2.0
// Compile probe: kCGImagePropertyWebPFrameInfoArray.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_constant_kCGImagePropertyWebPFrameInfoArray(_ r: Recorder) {
    let _: CFString = kCGImagePropertyWebPFrameInfoArray
    r.record("compiled", true)
}
