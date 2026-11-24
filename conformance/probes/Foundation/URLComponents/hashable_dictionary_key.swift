// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_hashable_dictionary_key(_ r: Recorder) {
    guard let parsed = URLComponents(string: "http://example.com/a?q=1") else {
        r.record("parsed", false)
        return
    }
    var built = URLComponents()
    built.scheme = "http"
    built.host = "example.com"
    built.path = "/a"
    built.query = "q=1"
    let table: [URLComponents: Int] = [parsed: 7]
    r.record("found", table[built])
}
