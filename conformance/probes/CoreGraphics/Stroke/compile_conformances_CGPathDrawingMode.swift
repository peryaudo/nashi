// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_Stroke_compile_conformances_CGPathDrawingMode(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    need(CGPathDrawingMode:BitwiseCopyable.self)
    r.record("compiles", true)
}
