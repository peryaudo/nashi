// SPDX-License-Identifier: Apache-2.0
// an IndexPath as a dictionary key under JSONEncoder.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_dictionary_key_json(_ r: Recorder) {
    let enc = JSONEncoder()
    enc.outputFormatting = [.sortedKeys]
    let d: [IndexPath: Int] = [[1, 2]: 7]
    r.record("json", String(decoding: try! enc.encode(d), as: UTF8.self))
}
