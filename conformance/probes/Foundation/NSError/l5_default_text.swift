// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_l5_default_text_Plain: Error {
    case a
}

enum PE_l5_default_text_NilDescription: LocalizedError {
    case a
    var errorDescription: String? { nil }
}

func probe_Foundation_NSError_l5_default_text(_ r: Recorder) {
    r.record("plain", (PE_l5_default_text_Plain.a as NSError).localizedDescription)
    r.record("nil_description", (PE_l5_default_text_NilDescription.a as NSError).localizedDescription)
}
