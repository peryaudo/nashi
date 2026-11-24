// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_year_boundary(_ r: Recorder) {
    r.record("lastSecondOf2000", Date(timeIntervalSinceReferenceDate: -1).description)
    r.record("lastSecondOf1999", Date(timeIntervalSinceReferenceDate: -31622401).description)
}
