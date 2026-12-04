// SPDX-License-Identifier: Apache-2.0
// E1: enumerateKeysAndObjects(_:) on 6 entries with the stop flag set on call 2: the number of calls.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

/// An NSString of a Swift string.
private func str(_ s: String) -> NSString { NSString(string: s) }

func probe_Foundation_NSDictionary_e1_stop_third_other(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<6).map { num($0) }, forKeys: (0..<6).map { str("k\($0)") })
    var calls = 0
    d.enumerateKeysAndObjects({ _, _, stop in
        calls += 1
        if calls == 2 { stop.pointee = true }
    })
    r.record("calls", calls)
}
