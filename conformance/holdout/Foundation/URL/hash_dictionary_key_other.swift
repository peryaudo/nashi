// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_dictionary_key_other(_ r: Recorder) {
    guard let a = URL(string: "https://example.org/x?1") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "https://example.org/x?2") else {
        r.record("parsed", false)
        return
    }
    let table: [URL: Int] = [a: 1, b: 2]
    r.record("count", table.count)
    r.record("first", table[a])
    r.record("second", table[b])
}
