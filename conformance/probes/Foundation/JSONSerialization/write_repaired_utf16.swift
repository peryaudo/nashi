// SPDX-License-Identifier: Apache-2.0
// U21: writing a string after the UTF-16 decoder replaces a lone surrogate.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_repaired_utf16(_ r: Recorder) {
    let units: [UInt16] = [0x0061, 0xD800, 0x0062]
    let repaired = String(decoding: units, as: UTF16.self)
    do {
        let data = try JSONSerialization.data(withJSONObject: [repaired], options: [])
        r.record("bytes", Array(data))
    } catch {
        let error = error as NSError
        r.record("domain", error.domain)
        r.record("code", error.code)
    }
}
