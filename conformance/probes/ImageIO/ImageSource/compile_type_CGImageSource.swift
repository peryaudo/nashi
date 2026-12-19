// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSource.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_type_CGImageSource(_ r: Recorder) {
    let _: CGImageSource.Type = CGImageSource.self
    r.record("compiled", true)
}
