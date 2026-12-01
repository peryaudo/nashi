// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f7_contains_precomposed_receiver(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("contains", ns("caf\u{E9}!").contains("e\u{301}"))
}
