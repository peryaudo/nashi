// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:NSObjectProtocol.
import Foundation
import ProbeKit

private func requiresNSUUIDNSObjectProtocol<T: NSObjectProtocol>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_NSObjectProtocol(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDNSObjectProtocol(NSUUID()))
}
