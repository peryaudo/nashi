// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_debug_description_fraction_and_nan(_ r: Recorder) {
    r.record("fraction", Date(timeIntervalSinceReferenceDate: 59.5).debugDescription)
    r.record("nan", Date(timeIntervalSinceReferenceDate: .nan).debugDescription)
}
