// SPDX-License-Identifier: Apache-2.0
// Compile probe: UUID:Decodable.
import Foundation
import ProbeKit

private func requiresUUIDDecodable<T: Decodable>(_: T) -> Bool { true }

func probe_Foundation_UUID_compile_conforms_UUID_Decodable(_ r: Recorder) {
    r.record("compiles", requiresUUIDDecodable(UUID()))
}
