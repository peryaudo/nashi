// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_fraction(_ r: Recorder) {
    r.record("almostOneSecond", Date(timeIntervalSinceReferenceDate: 0.999).description)
    r.record("halfSecond", Date(timeIntervalSinceReferenceDate: 59.5).description)
    r.record("minusHalfSecond", Date(timeIntervalSinceReferenceDate: -0.5).description)
    r.record("minusMillisecond", Date(timeIntervalSinceReferenceDate: -0.001).description)
}
