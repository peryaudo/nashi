// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conformances_CGMutablePath(_ r: Recorder) {
    func need<T: Equatable & Hashable>(_: T.Type) {}
    need(CGMutablePath.self)
    r.record("compiles", true)
}
