// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q1_equality_pairs_other(_ r: Recorder) {
    func pair(_ key: String, _ a: NSError, _ b: NSError) {
        r.record(key, [a == b, a.isEqual(b), b.isEqual(a), a.hash == b.hash])
    }
    let d = "probe.NSError.q1_equality_pairs_other"
    let other = d + ".other"
    let base = NSError(domain: d, code: -5, userInfo: ["k": "x"])
    pair("same_all", base, NSError(domain: d, code: -5, userInfo: ["k": "x"]))
    pair("same_no_userInfo", NSError(domain: d, code: -5), NSError(domain: d, code: -5))
    pair("codes_differ", NSError(domain: d, code: -5), NSError(domain: d, code: 500))
    pair("domains_differ", NSError(domain: d, code: -5), NSError(domain: other, code: -5))
    pair("userInfo_values_differ", base, NSError(domain: d, code: -5, userInfo: ["k": "y"]))
    pair("userInfo_against_none", base, NSError(domain: d, code: -5))
    pair("nil_against_empty", NSError(domain: d, code: -5, userInfo: nil), NSError(domain: d, code: -5, userInfo: [:]))
    pair("self", base, base)
}
