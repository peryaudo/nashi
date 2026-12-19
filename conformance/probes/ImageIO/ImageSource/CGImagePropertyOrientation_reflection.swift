// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_CGImagePropertyOrientation_reflection(_ r: Recorder) {
    r.record("type", String(reflecting: CGImagePropertyOrientation.self))
    r.record("value", String(reflecting: CGImagePropertyOrientation.up))
}
