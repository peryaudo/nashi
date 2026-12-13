// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:NSCoding.
import Foundation
import ProbeKit

private func requiresNSUUIDNSCoding<T: NSCoding>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_NSCoding(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDNSCoding(NSUUID()))
}
