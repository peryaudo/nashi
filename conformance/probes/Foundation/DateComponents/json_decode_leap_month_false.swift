// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_json_decode_leap_month_false(_ r: Recorder) {
    let b = try! JSONDecoder().decode(DateComponents.self, from: Data("{\"isLeapMonth\": false}".utf8))
    r.record("leap", b.isLeapMonth)
    r.record("equalsEmpty", b == DateComponents())
}
