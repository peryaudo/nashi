// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class AlternateEqualityProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_object_equality_alternate(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "nashi-test://other.invalid/equality")!)
    let first = AlternateEqualityProbeProtocol(request: request, cachedResponse: nil, client: nil)
    let sameRequest = AlternateEqualityProbeProtocol(request: request, cachedResponse: nil, client: nil)
    let otherRequest = URLRequest(url: URL(string: "nashi-test://other.invalid/equality/other")!)
    let differentRequest = AlternateEqualityProbeProtocol(request: otherRequest, cachedResponse: nil, client: nil)
    r.record("selfEqual", first.isEqual(first))
    r.record("sameRequestEqual", first.isEqual(sameRequest))
    r.record("differentRequestEqual", first.isEqual(differentRequest))
    r.record("selfHashStable", first.hash == first.hash)
    r.record("hashSetCount", Set([first, sameRequest, differentRequest]).count)
}
