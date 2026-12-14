// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_custom_root_slash(_ r: Recorder) {
    let empty = URLRequest(url: URL(string: "nashi-test://example.invalid")!)
    let slash = URLRequest(url: URL(string: "nashi-test://example.invalid/")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(empty, to: slash))
}
