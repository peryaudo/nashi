// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGImage_conforms_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(CGImage.self)
    r.record("compiles", true)
}
