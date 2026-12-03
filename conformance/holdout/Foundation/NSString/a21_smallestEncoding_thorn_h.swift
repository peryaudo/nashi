// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_smallestEncoding_thorn_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{DE}")
    r.record("smallestEncoding", Int(x.smallestEncoding))
}
