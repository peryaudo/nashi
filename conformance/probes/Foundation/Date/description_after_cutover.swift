// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_after_cutover(_ r: Recorder) {
    r.record("march1700", Date(timeIntervalSinceReferenceDate: -9493545600).description)
    r.record("september1752", Date(timeIntervalSinceReferenceDate: -7836480000).description)
    r.record("march1900", Date(timeIntervalSinceReferenceDate: -3182198400).description)
}
