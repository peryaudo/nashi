// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_CGInterpolationQuality_conforms_CustomDebugStringConvertible(_ r: Recorder) {
    let type: Any.Type = CGInterpolationQuality.self
    r.record("conforms", type is any CustomDebugStringConvertible.Type)
}
