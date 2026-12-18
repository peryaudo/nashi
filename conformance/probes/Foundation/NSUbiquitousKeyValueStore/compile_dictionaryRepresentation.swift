// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSUbiquitousKeyValueStore_compile_dictionaryRepresentation(_ r: Recorder) {
    let member: (NSUbiquitousKeyValueStore) -> [String: Any] = { $0.dictionaryRepresentation }
    _ = member
    r.record("compiled", true)
}
