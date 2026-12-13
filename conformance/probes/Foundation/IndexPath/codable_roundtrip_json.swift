// SPDX-License-Identifier: Apache-2.0
// JSON round trip.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_roundtrip_json(_ r: Recorder) {
    let enc = JSONEncoder()
    let dec = JSONDecoder()
    let ps: [IndexPath] = [[], [8], [1, 2, 3], [Int.min, 0, Int.max]]
    r.record("roundtrip", ps.map { (try! dec.decode(IndexPath.self, from: try! enc.encode($0))) == $0 })
}
