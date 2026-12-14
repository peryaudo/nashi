// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_equivalence_default_port_variant(_ r: Recorder) {
    let implicit = URLRequest(url: URL(string: "http://assets.invalid/document")!)
    let explicit = URLRequest(url: URL(string: "http://assets.invalid:80/document")!)
    r.record("equivalent", URLProtocol.requestIsCacheEquivalent(implicit, to: explicit))
}
