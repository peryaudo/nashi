// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:AdditiveArithmetic, extension CGFloat : AdditiveArithmetic.
import Foundation
import ProbeKit

private func requiresAdditiveArithmetic<T: AdditiveArithmetic>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_AdditiveArithmetic(_ r: Recorder) {
    r.record("compiles", requiresAdditiveArithmetic(CGFloat.self))
}
