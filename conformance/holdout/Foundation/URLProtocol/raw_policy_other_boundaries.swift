// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_raw_policy_other_boundaries(_ r: Recorder) {
    let policies: [URLCache.StoragePolicy] = [.allowed, .allowedInMemoryOnly, .notAllowed]
    r.record("rawValues", policies.map { String($0.rawValue) })
    let candidates: [UInt] = [1, 2, 4, UInt.max - 1]
    for candidate in candidates {
        let policy = URLCache.StoragePolicy(rawValue: candidate)
        r.record(String(candidate), policy.map { String($0.rawValue) })
    }
}
