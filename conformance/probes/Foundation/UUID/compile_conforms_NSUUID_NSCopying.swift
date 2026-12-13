// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:NSCopying.
import Foundation
import ProbeKit

private func requiresNSUUIDNSCopying<T: NSCopying>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_NSCopying(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDNSCopying(NSUUID()))
}
