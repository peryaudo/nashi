// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusUnexpectedEOF.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusUnexpectedEOF(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusUnexpectedEOF
    r.record("compiled", true)
}
