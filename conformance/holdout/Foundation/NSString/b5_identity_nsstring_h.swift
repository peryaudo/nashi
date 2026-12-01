// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_b5_identity_nsstring_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns(String(repeating: "klmnopqrst", count: 4))
    let back = (x as String) as NSString
    r.record("identical", back === x)
    withExtendedLifetime([x, back]) {}
}
