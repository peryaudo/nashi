// SPDX-License-Identifier: Apache-2.0
// E2: dataRepresentation of a URL made from data.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_e2_data_space_other(_ r: Recorder) {
    func bytes(_ d: Data) -> [Int] { d.map { Int($0) } }
    let raw: [UInt8] = Array("https://example.org/x  y".utf8)
    let n = NSURL(dataRepresentation: Data(raw), relativeTo: nil)
    r.record("bytes", bytes(n.dataRepresentation))
    r.record("unchanged", n.dataRepresentation == Data(raw))
}
