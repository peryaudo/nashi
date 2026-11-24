// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_hash_dictionary_key(_ r: Recorder) {
    guard let a = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    guard let b = URL(string: "http://example.com/b") else {
        r.record("parsed", false)
        return
    }
    let table: [URL: String] = [a: "first", b: "second"]
    r.record("count", table.count)
    r.record("first", table[a])
    r.record("second", table[b])
}
