// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_a14_bool_minus_minus_1(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("boolValue", ns("--1").boolValue)
}
