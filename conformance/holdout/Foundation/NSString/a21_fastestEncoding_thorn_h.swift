// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a21_fastestEncoding_thorn_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{DE}")
    r.record("fastestEncoding", Int(x.fastestEncoding))
}
