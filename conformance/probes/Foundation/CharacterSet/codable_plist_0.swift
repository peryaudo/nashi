// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_codable_plist_0(_ r: Recorder) {
    let set: CharacterSet = CharacterSet(charactersIn: "a")
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .xml
    do {
        let data = try encoder.encode(set)
        let decoded = try PropertyListDecoder().decode(CharacterSet.self, from: data)
        r.record("roundTrip", set == decoded)
        r.record("text", String(decoding: data, as: UTF8.self))
    } catch {
        r.record("encodedAndDecoded", false)
    }
}
