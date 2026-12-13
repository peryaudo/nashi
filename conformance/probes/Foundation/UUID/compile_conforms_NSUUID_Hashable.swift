// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:Hashable.
import Foundation
import ProbeKit

private func requiresNSUUIDHashable<T: Hashable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_Hashable(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDHashable(NSUUID()))
}
