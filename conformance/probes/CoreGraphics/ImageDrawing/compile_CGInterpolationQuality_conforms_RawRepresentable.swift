// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_ImageDrawing_compile_CGInterpolationQuality_conforms_RawRepresentable(_ r: Recorder) {
    func need<T: RawRepresentable>(_: T.Type) {}
    need(CGInterpolationQuality.self)
    r.record("compiles", true)
}
