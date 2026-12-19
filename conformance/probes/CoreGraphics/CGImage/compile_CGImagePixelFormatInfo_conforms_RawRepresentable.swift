// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImagePixelFormatInfo_conforms_RawRepresentable(_ r: Recorder) {
    func need<T: RawRepresentable>(_: T.Type) {}
    need(CGImagePixelFormatInfo.self)
    r.record("compiles", true)
}
