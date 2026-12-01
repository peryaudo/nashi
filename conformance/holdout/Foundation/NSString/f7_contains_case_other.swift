// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_f7_contains_case_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("contains", ns("World").contains("world"))
}
