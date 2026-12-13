// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Sendable.
import Foundation
import ProbeKit

private func requiresUUIDSendable<T: Sendable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Sendable(_ r: Recorder) {
    r.record("compiles", requiresUUIDSendable(UUID()))
}
