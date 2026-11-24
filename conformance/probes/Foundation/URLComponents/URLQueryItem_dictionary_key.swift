// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_dictionary_key(_ r: Recorder) {
    var key = URLQueryItem(name: "x", value: nil)
    key.name = "n"
    key.value = "v"
    let table: [URLQueryItem: Int] = [URLQueryItem(name: "n", value: "v"): 7]
    r.record("found", table[key])
}
