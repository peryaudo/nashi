// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSNumber_x3_anyhashable_bool_true(_ r: Recorder) {
    let n = AnyHashable(NSNumber(value: true))
    r.record("bool", n == AnyHashable(true))
    r.record("int", n == AnyHashable(Int(1)))
}
