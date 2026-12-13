// SPDX-License-Identifier: Apache-2.0
// JSON text for several paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_json_encode_forms(_ r: Recorder) {
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    let ps: [IndexPath] = [[], [1], [1, 2], [1, 2, 3], [-1, Int.max]]
    r.record("json", ps.map { String(decoding: try! enc.encode($0), as: UTF8.self) })
}
