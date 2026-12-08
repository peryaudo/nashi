// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Equatable, extension CGFloat : Equatable.
import Foundation
import ProbeKit

private func requiresEquatable<T: Equatable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Equatable(_ r: Recorder) {
    r.record("compiles", requiresEquatable(CGFloat.self))
}
