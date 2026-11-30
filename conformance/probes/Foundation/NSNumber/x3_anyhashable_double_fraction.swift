// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x3_anyhashable_double_fraction(_ r: Recorder) {
    let n = AnyHashable(NSNumber(value: Double(1.5)))
    r.record("double", n == AnyHashable(Double(1.5)))
    r.record("float", n == AnyHashable(Float(1.5)))
}
