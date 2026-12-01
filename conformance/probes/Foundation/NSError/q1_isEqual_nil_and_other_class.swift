// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q1_isEqual_nil_and_other_class(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.q1_isEqual_nil_and_other_class", code: 1)
    r.record("nil", e.isEqual(nil))
    r.record("string", e.isEqual(NSString(string: "probe.NSError.q1_isEqual_nil_and_other_class")))
    r.record("number", e.isEqual(NSNumber(value: 1)))
}
