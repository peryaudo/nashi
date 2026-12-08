// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_description_powers_of_ten(_ r: Recorder) {
    let powers: [Double] = [1e12, 1e13, 1e14, 1e15, 1e16, 1e17]
    r.record("positive", powers.map { Date(timeIntervalSinceReferenceDate: $0).description })
    r.record("negative", powers.map { Date(timeIntervalSinceReferenceDate: -$0).description })
}
