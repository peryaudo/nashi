// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_hash_dictionary_key(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let a = URLRequest(url: u)
    let d: [URLRequest: Int] = [a: 1]
    r.record("value", d[URLRequest(url: u)])
}
