// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_codable_json_0(_ r: Recorder) {
    let set: CharacterSet = CharacterSet(charactersIn: "a")
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    do {
        let data = try encoder.encode(set)
        let decoded = try JSONDecoder().decode(CharacterSet.self, from: data)
        r.record("roundTrip", set == decoded)
        r.record("text", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("encodedAndDecoded", false)
    }
}
