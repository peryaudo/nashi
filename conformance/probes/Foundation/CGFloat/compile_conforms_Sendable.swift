// SPDX-License-Identifier: Apache-2.0
// Compile probe: CGFloat:Sendable, extension CGFloat : Sendable.
import Foundation
import ProbeKit

private func requiresSendable<T: Sendable>(_: T.Type) -> Bool { true }

func probe_Foundation_CGFloat_compile_conforms_Sendable(_ r: Recorder) {
    r.record("compiles", requiresSendable(CGFloat.self))
}
