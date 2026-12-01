// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p6_description_key_strings(_ r: Recorder) {
    let values: [String] = ["P6 ordinary", "P6 \u{00E9}\u{65E5}\nsecond line", ""]
    let plain = NSError(domain: "probe.NSError.p6_description_key_strings", code: 6).localizedDescription
    let read = values.map { NSError(domain: "probe.NSError.p6_description_key_strings", code: 6, userInfo: [NSLocalizedDescriptionKey: $0]).localizedDescription }
    r.record("returned_unchanged", zip(values, read).map { $0 == $1 })
    r.record("returned_default", read.map { $0 == plain })
}
