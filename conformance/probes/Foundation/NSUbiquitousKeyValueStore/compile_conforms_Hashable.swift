// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func requireConformance<T: Hashable>(_ type: T.Type) {}

func probe_Foundation_NSUbiquitousKeyValueStore_compile_conforms_Hashable(_ r: Recorder) {
    requireConformance(NSUbiquitousKeyValueStore.self)
    r.record("compiled", true)
}
