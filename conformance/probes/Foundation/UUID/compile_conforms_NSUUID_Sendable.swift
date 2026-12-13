// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:Sendable.
import Foundation
import ProbeKit

private func requiresNSUUIDSendable<T: Sendable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_Sendable(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDSendable(NSUUID()))
}
