// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_policy_reflection(_ r: Recorder) {
    let policies: [URLCache.StoragePolicy] = [.allowed, .allowedInMemoryOnly, .notAllowed]
    r.record("caseNames", policies.map { String(reflecting: $0) })
}
