// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:NSSecureCoding.
import Foundation
import ProbeKit

private func requiresNSUUIDNSSecureCoding<T: NSSecureCoding>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_NSSecureCoding(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDNSSecureCoding(NSUUID()))
}
