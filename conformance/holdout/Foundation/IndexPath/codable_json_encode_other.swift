// SPDX-License-Identifier: Apache-2.0
// JSON text for other paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_json_encode_other(_ r: Recorder) {
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    let ps: [IndexPath] = [[0], [10, 20], [3, 2, 1, 0]]
    r.record("json", ps.map { String(decoding: try! enc.encode($0), as: UTF8.self) })
}
