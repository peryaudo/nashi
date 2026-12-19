// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusIncomplete.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusIncomplete(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusIncomplete
    r.record("compiled", true)
}
