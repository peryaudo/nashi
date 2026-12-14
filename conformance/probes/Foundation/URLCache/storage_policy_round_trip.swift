// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCache_storage_policy_round_trip(_ r: Recorder) {
    let cases: [URLCache.StoragePolicy] = [.allowed, .allowedInMemoryOnly, .notAllowed]
    r.record("roundTrips", cases.map { URLCache.StoragePolicy(rawValue: $0.rawValue) == $0 })
}
