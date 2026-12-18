// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conformances_CGPathFillRule(_ r: Recorder) {
    func need<T: Equatable & Hashable & RawRepresentable>(_: T.Type) {}
    need(CGPathFillRule.self)
    r.record("compiles", true)
}
