// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m9_copy_identity_immutable_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let forty = ns(String(repeating: "abcdefghij", count: 4))
    let c = forty.copy() as AnyObject
    r.record("identical", c === forty)
    withExtendedLifetime(forty) {}
    withExtendedLifetime(c) {}
}
