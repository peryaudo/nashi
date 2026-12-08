// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:FloatingPoint, extension CGFloat : FloatingPoint.
import Foundation
import ProbeKit

private func requiresFloatingPoint<T: FloatingPoint>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_FloatingPoint(_ r: Recorder) {
    r.record("compiles", requiresFloatingPoint(CGFloat.self))
}
