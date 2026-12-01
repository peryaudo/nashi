// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l2_description_three_ways_other_E: LocalizedError {
    case a
    var errorDescription: String? { "Other \u{00E9} description" }
}

func probe_Foundation_NSError_l2_description_three_ways_other(_ r: Recorder) {
    let v = PE_l2_description_three_ways_other_E.a
    let existential: any Error = v
    r.record("value", v.localizedDescription)
    r.record("existential", existential.localizedDescription)
    r.record("nserror", (v as NSError).localizedDescription)
}
