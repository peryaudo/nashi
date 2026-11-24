// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_nan(_ r: Recorder) {
    r.record("description", Date(timeIntervalSinceReferenceDate: .nan).description)
}
