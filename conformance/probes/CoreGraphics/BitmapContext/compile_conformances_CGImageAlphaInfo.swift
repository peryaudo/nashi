// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import ProbeKit

func probe_CoreGraphics_BitmapContext_compile_conformances_CGImageAlphaInfo(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & Hashable & RawRepresentable & Sendable>(_: T.Type) {}
    need(CGImageAlphaInfo.self)
    r.record("compiles", true)
}
