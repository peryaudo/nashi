// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_with_nil_fraction(_ r: Recorder) {
    r.record("halfSecond", Date(timeIntervalSinceReferenceDate: 59.5).description(with: nil))
    r.record("minusHalfSecond", Date(timeIntervalSinceReferenceDate: -0.5).description(with: nil))
}
