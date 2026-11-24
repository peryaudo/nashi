// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_infinite(_ r: Recorder) {
    r.record("positive", Date(timeIntervalSinceReferenceDate: .infinity).description)
    r.record("negative", Date(timeIntervalSinceReferenceDate: -.infinity).description)
}
