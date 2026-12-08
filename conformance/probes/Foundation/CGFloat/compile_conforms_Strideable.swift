// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Strideable, extension CGFloat : Strideable.
import Foundation
import ProbeKit

private func requiresStrideable<T: Strideable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Strideable(_ r: Recorder) {
    r.record("compiles", requiresStrideable(CGFloat.self))
}
