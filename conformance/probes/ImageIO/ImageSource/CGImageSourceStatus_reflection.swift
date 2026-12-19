// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImageSourceStatus_reflection(_ r: Recorder) {
    r.record("type", String(reflecting: CGImageSourceStatus.self))
    r.record("value", String(reflecting: CGImageSourceStatus.statusUnexpectedEOF))
}
