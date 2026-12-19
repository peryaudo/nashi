// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusReadingHeader.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusReadingHeader(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusReadingHeader
    r.record("compiled", true)
}
