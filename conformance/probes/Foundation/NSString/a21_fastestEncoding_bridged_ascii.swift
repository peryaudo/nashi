// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_fastestEncoding_bridged_ascii(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s: String = "abc"
    let x = s as NSString
    r.record("fastestEncoding", Int(x.fastestEncoding))
}
