// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_smallestEncoding_ascii_300(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns(String(repeating: "a", count: 300))
    r.record("smallestEncoding", Int(x.smallestEncoding))
}
