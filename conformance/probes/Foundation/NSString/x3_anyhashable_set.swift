// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x3_anyhashable_set(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let s: Set<AnyHashable> = [AnyHashable("abc"), AnyHashable(ns("abc")), AnyHashable(NSMutableString(string: "abc"))]
    r.record("count", s.count)
}
