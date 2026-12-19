// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.init(rawValue:).
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_init_rawValue(_ r: Recorder) {
    let _: (Int32) -> CGImageSourceStatus? = CGImageSourceStatus.init(rawValue:)
    r.record("compiled", true)
}
