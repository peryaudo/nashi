// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v1_3_75_floatValue(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("floatValue", String(ns("3.75").floatValue))
}
