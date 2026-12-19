// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusInvalidData.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusInvalidData(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusInvalidData
    r.record("compiled", true)
}
