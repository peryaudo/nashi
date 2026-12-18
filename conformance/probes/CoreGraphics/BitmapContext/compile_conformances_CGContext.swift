// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conformances_CGContext(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CGContext.self)
    r.record("compiles", true)
}
