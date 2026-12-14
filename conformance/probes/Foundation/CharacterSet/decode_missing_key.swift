// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_decode_missing_key(_ r: Recorder) {
    let data = Data(#"{}"#.utf8)
    do {
        let set = try JSONDecoder().decode(CharacterSet.self, from: data)
        r.record("bitmapSize", set.bitmapRepresentation.count)
        r.record("containsNUL", set.contains("\u{0}"))
    } catch DecodingError.keyNotFound(let key, _) {
        r.record("missingKey", key.stringValue)
    } catch {
        r.record("otherError", true)
    }
}
