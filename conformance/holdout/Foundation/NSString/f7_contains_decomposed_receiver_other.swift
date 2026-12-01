// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f7_contains_decomposed_receiver_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("contains", ns("mu\u{308}d").contains("\u{FC}"))
}
