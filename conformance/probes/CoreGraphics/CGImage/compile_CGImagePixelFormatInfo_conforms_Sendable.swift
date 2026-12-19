// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_conforms_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(CGImagePixelFormatInfo.self)
    r.record("compiles", true)
}
