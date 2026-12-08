// SPDX-License-Identifier: Apache-2.0
// E2: dataRepresentation of an NSURL bridged from a URL made from data.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e2_bridged_from_data(_ r: Recorder) {
    func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }
    guard let u = URL(dataRepresentation: Data("http://example.com/%7e".utf8), relativeTo: nil) else {
        r.record("unwrapped_u", false)
        return
    }
    let n = u as NSURL
    r.record("bytes", bytes(n.dataRepresentation))
    r.record("url_bytes", bytes(u.dataRepresentation))
}
