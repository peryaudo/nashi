// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c11_isEqual_number_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("isEqual", ns("7").isEqual(NSNumber(value: 7)))
}
