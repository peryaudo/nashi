// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q1_equality_pairs(_ r: Recorder) {
    func pair(_ key: String, _ a: NSError, _ b: NSError) {
        r.record(key, [a == b, a.isEqual(b), b.isEqual(a), a.hash == b.hash])
    }
    let d = "probe.NSError.q1_equality_pairs"
    let other = d + ".other"
    let base = NSError(domain: d, code: 1, userInfo: ["k": "v"])
    pair("same_all", base, NSError(domain: d, code: 1, userInfo: ["k": "v"]))
    pair("same_no_userInfo", NSError(domain: d, code: 1), NSError(domain: d, code: 1))
    pair("codes_differ", NSError(domain: d, code: 1), NSError(domain: d, code: 2))
    pair("domains_differ", NSError(domain: d, code: 1), NSError(domain: other, code: 1))
    pair("userInfo_values_differ", base, NSError(domain: d, code: 1, userInfo: ["k": "w"]))
    pair("userInfo_against_none", base, NSError(domain: d, code: 1))
    pair("nil_against_empty", NSError(domain: d, code: 1, userInfo: nil), NSError(domain: d, code: 1, userInfo: [:]))
    pair("self", base, base)
}
