// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_class_reflection(_ r: Recorder) {
    r.record("source", String(reflecting: CGImageSource.self))
    r.record("array", String(reflecting: CFArray.self))
}
