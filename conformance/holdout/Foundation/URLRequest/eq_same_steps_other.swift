// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_eq_same_steps_other(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var a = URLRequest(url: u, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 7)
    var b = URLRequest(url: u, cachePolicy: .returnCacheDataElseLoad, timeoutInterval: 7)
    a.httpBody = Data([4])
    b.httpBody = Data([4])
    r.record("equal", a == b)
    r.record("hash_equal", a.hashValue == b.hashValue)
}
