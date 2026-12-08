// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Hashable, extension CGFloat : Hashable.
import Foundation
import ProbeKit

private func requiresHashable<T: Hashable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Hashable(_ r: Recorder) {
    r.record("compiles", requiresHashable(CGFloat.self))
}
