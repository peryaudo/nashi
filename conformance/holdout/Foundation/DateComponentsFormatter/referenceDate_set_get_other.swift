// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_referenceDate_set_get_other(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.referenceDate = Date(timeIntervalSinceReferenceDate: -86400.5)
    r.record("set", f.referenceDate?.timeIntervalSinceReferenceDate)
}
