// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Encodable.
import Foundation
import ProbeKit

private func requiresUUIDEncodable<T: Encodable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Encodable(_ r: Recorder) {
    r.record("compiles", requiresUUIDEncodable(UUID()))
}
