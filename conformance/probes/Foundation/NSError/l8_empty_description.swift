// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l8_empty_description_E: LocalizedError {
    case a
    var errorDescription: String? { "" }
}

func probe_Foundation_NSError_l8_empty_description(_ r: Recorder) {
    let n = PE_l8_empty_description_E.a as NSError
    let text = n.localizedDescription
    let same = NSError(domain: n.domain, code: n.code)
    r.record("is_empty", text.isEmpty)
    r.record("equals_plain_nserror", text == same.localizedDescription)
}
