// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_v3_key_case(_ r: Recorder) {
    let key = NSLocalizedDescriptionKey
    let first = String(key.prefix(1))
    let flipped = first == first.uppercased() ? first.lowercased() : first.uppercased()
    let other = flipped + String(key.dropFirst())
    let e = NSError(domain: "probe.NSError.v3_key_case", code: 4, userInfo: [other: "V3-VALUE"])
    let plain = NSError(domain: "probe.NSError.v3_key_case", code: 4)
    r.record("other_differs_from_key", other != key)
    r.record("description_is_value", e.localizedDescription == "V3-VALUE")
    r.record("description_is_default", e.localizedDescription == plain.localizedDescription)
}
