// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_negative_year(_ r: Recorder) {
    r.record("fourYearsBeforeYearOne", Date(timeIntervalSinceReferenceDate: -63240134400).description)
    r.record("threeDigits", Date(timeIntervalSinceReferenceDate: -70000000000).description)
    r.record("fourDigits", Date(timeIntervalSinceReferenceDate: -200000000000).description)
}
