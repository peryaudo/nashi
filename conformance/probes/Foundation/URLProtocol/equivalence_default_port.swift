// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_default_port(_ r: Recorder) {
    let implicit = URLRequest(url: URL(string: "https://example.invalid/feed")!)
    let explicit = URLRequest(url: URL(string: "https://example.invalid:443/feed")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(implicit, to: explicit))
}
