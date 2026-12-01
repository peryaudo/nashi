// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k3_one_type(_ r: Recorder) {
    let a: String.CompareOptions = NSString.CompareOptions.caseInsensitive
    let b: NSString.CompareOptions = a
    let c: String.CompareOptions = b
    r.record("equal", a == b && b == c)
}
