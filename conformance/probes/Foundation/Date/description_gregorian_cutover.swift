// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_gregorian_cutover(_ r: Recorder) {
    r.record("secondBefore15October1582", Date(timeIntervalSinceReferenceDate: -13197600001).description)
    r.record("midnight15October1582", Date(timeIntervalSinceReferenceDate: -13197600000).description)
}
