// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_description_negative_and_large(_ r: Recorder) {
    r.record("negative", DateComponents(year: -3, day: -1).description)
    r.record("large", DateComponents(year: Int.max - 1).description)
    r.record("zero", DateComponents(hour: 0).description)
}
