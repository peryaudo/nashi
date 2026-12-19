// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_conformances_CGGradient(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CGGradient.self)
    r.record("compiles", true)
}
