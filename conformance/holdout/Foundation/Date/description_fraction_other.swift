// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_fraction_other(_ r: Recorder) {
    r.record("halfSecond", Date(timeIntervalSinceReferenceDate: 0.5).description)
    r.record("almostTwoSeconds", Date(timeIntervalSinceReferenceDate: 1.999).description)
    r.record("minusOneAndHalf", Date(timeIntervalSinceReferenceDate: -1.5).description)
    r.record("minusAlmostMinute", Date(timeIntervalSinceReferenceDate: -59.999).description)
    r.record("negativeZero", Date(timeIntervalSince1970: -0.0).description)
    r.record("leapDay2000", Date(timeIntervalSinceReferenceDate: -26524800).description)
}
