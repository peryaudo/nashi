// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p7_receiver_trailing_separator(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("appendingPathComponent", ns("a/").appendingPathComponent("x"))
}
