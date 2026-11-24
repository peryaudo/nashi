// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_five_digit_year(_ r: Recorder) {
    r.record("lastSecondOf9999", Date(timeIntervalSinceReferenceDate: 252423993599).description)
    r.record("firstSecondOf10000", Date(timeIntervalSinceReferenceDate: 252423993600).description)
}
