// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_huge(_ r: Recorder) {
    r.record("positive", Date(timeIntervalSinceReferenceDate: 1e18).description)
    r.record("negative", Date(timeIntervalSinceReferenceDate: -1e18).description)
}
