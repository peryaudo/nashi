// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_k1_init_two_arguments(_ r: Recorder) {
    let two = NSError(domain: "probe.NSError.k1_init_two_arguments", code: 3)
    let three = NSError(domain: "probe.NSError.k1_init_two_arguments", code: 3, userInfo: nil)
    r.record("two_domain_matches", two.domain == "probe.NSError.k1_init_two_arguments")
    r.record("two_code", two.code)
    r.record("two_userInfo_count", two.userInfo.count)
    r.record("three_domain_matches", three.domain == "probe.NSError.k1_init_two_arguments")
    r.record("three_code", three.code)
    r.record("three_userInfo_count", three.userInfo.count)
    r.record("equal", two == three)
}
