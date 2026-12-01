// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_dictionary(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    var d: [AnyHashable: Int] = [:]
    d["abc"] = 5
    r.record("value", d[AnyHashable(ns("abc"))] ?? -1)
}
