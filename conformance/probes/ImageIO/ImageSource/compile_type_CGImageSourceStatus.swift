// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_type_CGImageSourceStatus(_ r: Recorder) {
    let _: CGImageSourceStatus.Type = CGImageSourceStatus.self
    r.record("compiled", true)
}
