// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_smallestEncoding_e_acute_pi(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{E9}\u{3C0}")
    r.record("smallestEncoding", Int(x.smallestEncoding))
}
