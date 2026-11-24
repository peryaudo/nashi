// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_twoDigitStartDate_default_is_set(_ r: Recorder) {
    let f = DateFormatter()
    r.record("isNil", f.twoDigitStartDate == nil)
}
