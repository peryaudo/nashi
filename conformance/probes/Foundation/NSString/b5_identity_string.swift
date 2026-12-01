// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b5_identity_string(_ r: Recorder) {
    let s = String(repeating: "abcdefghij", count: 4)
    let a = s as NSString
    let b = s as NSString
    r.record("identical", a === b)
    withExtendedLifetime([a, b]) {}
}
