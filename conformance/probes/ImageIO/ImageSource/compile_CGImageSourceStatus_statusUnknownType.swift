// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusUnknownType.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusUnknownType(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusUnknownType
    r.record("compiled", true)
}
