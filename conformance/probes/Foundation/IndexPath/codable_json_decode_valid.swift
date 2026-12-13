// SPDX-License-Identifier: Apache-2.0
// JSON decode of valid documents.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_codable_json_decode_valid(_ r: Recorder) {
    let dec = JSONDecoder()
    func get(_ s: String) -> [Int]? { (try? dec.decode(IndexPath.self, from: Data(s.utf8))).map { Array($0) } }
    r.record("empty", get(#"{"indexes":[]}"#))
    r.record("two", get(#"{"indexes":[4,5]}"#))
    r.record("extraKey", get(#"{"indexes":[1],"extra":0}"#))
}
