// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGImage_compile_CGDataProviderDirectCallbacks_conforms_Sendable(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(CGDataProviderDirectCallbacks.self)
    r.record("compiles", true)
}
