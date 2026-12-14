// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_policy(_ r: Recorder) {
    let first = URLRequest(url: URL(string: "https://example.invalid/a")!)
    var second = URLRequest(url: URL(string: "https://example.invalid/a")!)
    second.cachePolicy = .reloadIgnoringLocalCacheData
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(first, to: second))
}
