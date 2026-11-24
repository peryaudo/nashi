// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_infinities(_ r: Recorder) {
    let endless = Date(timeIntervalSinceReferenceDate: .infinity)
    r.record("infinityEqualsInfinity", endless == Date(timeIntervalSinceReferenceDate: .infinity))
    r.record("infinityEqualsNegativeInfinity", endless == Date(timeIntervalSinceReferenceDate: -.infinity))
}
