// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a1_init_isEqual_substring_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", NSString().isEqual(to: ns("abc").substring(to: 0)))
}
