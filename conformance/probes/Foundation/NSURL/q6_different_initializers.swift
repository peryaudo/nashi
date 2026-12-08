// SPDX-License-Identifier: Apache-2.0
// Q6: == and != on NSURL against isEqual(_:).
import Foundation
import ProbeKit

func probe_Foundation_NSURL_q6_different_initializers(_ r: Recorder) {
    guard let a = NSURL(string: "file:///nashi/a") else {
        r.record("unwrapped_a", false)
        return
    }
    let b = NSURL(fileURLWithPath: "/nashi/a", isDirectory: false)
    r.record("equalOperator", a == b)
    r.record("notEqualOperator", a != b)
    r.record("isEqual", a.isEqual(b))
}
