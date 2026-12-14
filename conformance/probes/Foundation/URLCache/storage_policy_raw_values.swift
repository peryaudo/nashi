// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_storage_policy_raw_values(_ r: Recorder) {
    r.record("allowed", URLCache.StoragePolicy.allowed.rawValue)
    r.record("memoryOnly", URLCache.StoragePolicy.allowedInMemoryOnly.rawValue)
    r.record("notAllowed", URLCache.StoragePolicy.notAllowed.rawValue)
    for raw in UInt(0)...3 {
        r.record("input\(raw)", URLCache.StoragePolicy(rawValue: raw).map { String($0.rawValue) } ?? "nil")
    }
}
