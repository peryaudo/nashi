// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_leap_day(_ r: Recorder) {
    r.record("description", Date(timeIntervalSinceReferenceDate: 730900800).description)
}
