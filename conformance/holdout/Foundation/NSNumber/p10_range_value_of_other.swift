// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_p10_range_value_of_other(_ r: Recorder) {
    let v = NSValue(range: NSRange(location: 0, length: 77))
    let back = v.value(of: NSRange.self)
    r.record("location", back.map { $0.location })
    r.record("length", back.map { $0.length })
}
