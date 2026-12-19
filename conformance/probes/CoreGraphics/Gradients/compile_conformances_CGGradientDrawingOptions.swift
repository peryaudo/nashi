// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import CoreFoundation
import Foundation
import ProbeKit

func probe_CoreGraphics_Gradients_compile_conformances_CGGradientDrawingOptions(_ r: Recorder) {
    func need<T: BitwiseCopyable & Equatable & ExpressibleByArrayLiteral & OptionSet & RawRepresentable & Sendable & SetAlgebra>(_: T.Type) {}
    need(CGGradientDrawingOptions.self)
    r.record("compiles", true)
}
