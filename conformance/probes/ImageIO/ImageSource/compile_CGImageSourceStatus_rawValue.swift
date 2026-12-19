// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.rawValue.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_rawValue(_ r: Recorder) {
    let _: (CGImageSourceStatus) -> Int32 = { $0.rawValue }
    r.record("compiled", true)
}
