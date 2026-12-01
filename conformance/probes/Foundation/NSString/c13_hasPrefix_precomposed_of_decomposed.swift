// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c13_hasPrefix_precomposed_of_decomposed(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("hasPrefix", ns("e\u{301}x").hasPrefix("\u{E9}"))
}
