// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:Equatable.
import Foundation
import ProbeKit

private func requiresNSUUIDEquatable<T: Equatable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_Equatable(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDEquatable(NSUUID()))
}
