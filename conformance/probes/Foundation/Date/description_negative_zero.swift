// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_negative_zero(_ r: Recorder) {
    r.record("description", Date(timeIntervalSinceReferenceDate: -0.0).description)
}
