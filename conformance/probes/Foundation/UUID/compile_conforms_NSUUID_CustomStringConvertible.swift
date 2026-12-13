// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID:CustomStringConvertible.
import Foundation
import ProbeKit

private func requiresNSUUIDCustomStringConvertible<T: CustomStringConvertible>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_NSUUID_CustomStringConvertible(_ r: Recorder) {
    r.record("compiles", requiresNSUUIDCustomStringConvertible(NSUUID()))
}
