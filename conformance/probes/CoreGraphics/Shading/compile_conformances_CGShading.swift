// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Shading_compile_conformances_CGShading(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CGShading.self)
    r.record("compiles", true)
}
