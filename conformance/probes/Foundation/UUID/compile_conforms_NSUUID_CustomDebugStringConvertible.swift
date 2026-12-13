// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:CustomDebugStringConvertible.
import Foundation
import ProbeKit

private func requiresNSUUIDCustomDebugStringConvertible<T: CustomDebugStringConvertible>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_CustomDebugStringConvertible(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDCustomDebugStringConvertible(NSUUID()))
}
