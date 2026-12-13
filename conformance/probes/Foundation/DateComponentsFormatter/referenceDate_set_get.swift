// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_referenceDate_set_get(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.referenceDate = Date(timeIntervalSinceReferenceDate: 12345)
    r.record("set", f.referenceDate?.timeIntervalSinceReferenceDate)
    f.referenceDate = nil
    r.record("isNil", f.referenceDate == nil)
    r.record("afterNil", f.referenceDate?.timeIntervalSinceReferenceDate)
}
