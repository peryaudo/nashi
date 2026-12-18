// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conformances_CGBitmapInfo(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SetAlgebra>(_: T.Type) {}
    need(CGBitmapInfo.self)
    r.record("compiles", true)
}
