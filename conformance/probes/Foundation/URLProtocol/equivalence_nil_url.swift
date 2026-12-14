// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_nil_url(_ r: Recorder) {
    let present = URLRequest(url: URL(string: "https://example.invalid/feed")!)
    var missing = present
    missing.url = nil
    r.record("bothMissing", URLProtocol.requestIsCacheEquivalent(missing, to: missing))
    r.record("firstMissing", URLProtocol.requestIsCacheEquivalent(missing, to: present))
    r.record("secondMissing", URLProtocol.requestIsCacheEquivalent(present, to: missing))
}
