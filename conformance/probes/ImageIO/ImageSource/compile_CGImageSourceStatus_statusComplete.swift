// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGImageSourceStatus.statusComplete.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_compile_CGImageSourceStatus_statusComplete(_ r: Recorder) {
    let _: CGImageSourceStatus = .statusComplete
    r.record("compiled", true)
}
