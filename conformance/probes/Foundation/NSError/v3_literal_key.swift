// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_v3_literal_key(_ r: Recorder) {
    let literal = String(String(NSLocalizedDescriptionKey).unicodeScalars.map { Character($0) })
    let e = NSError(domain: "probe.NSError.v3_literal_key", code: 4, userInfo: [literal: "V3-VALUE"])
    r.record("literal_equals_constant", literal == NSLocalizedDescriptionKey)
    r.record("localizedDescription_is_value", e.localizedDescription == "V3-VALUE")
}
