// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_length_int_longer(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: Int = ns("abcdefg").length
    r.record("length", v)
}
