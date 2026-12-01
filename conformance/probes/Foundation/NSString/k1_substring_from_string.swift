// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_substring_from_string(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: String = ns("abc").substring(from: 1)
    r.record("substring", v)
}
