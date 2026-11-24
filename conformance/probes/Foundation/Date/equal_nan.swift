// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_equal_nan(_ r: Recorder) {
    let undefined = Date(timeIntervalSinceReferenceDate: .nan)
    r.record("nanEqualsItself", undefined == undefined)
    r.record("nanEqualsOtherNaN", undefined == Date(timeIntervalSinceReferenceDate: .nan))
    r.record("nanNotEqualItself", undefined != undefined)
}
