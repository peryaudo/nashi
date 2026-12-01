// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c12_hash_two_spellings(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("equal", ns("\u{E9}").hash == ns("e\u{301}").hash)
}
