// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_conformances_CGFunctionCallbacks(_ r: Recorder) {
    func need<T: BitwiseCopyable & Sendable>(_: T.Type) {}
    need(CGFunctionCallbacks.self)
    r.record("compiles", true)
}
