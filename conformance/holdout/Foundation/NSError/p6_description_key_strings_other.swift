// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p6_description_key_strings_other(_ r: Recorder) {
    let values: [String] = [" ", "\u{1F600}", "tab\there"]
    let plain = NSError(domain: "probe.NSError.p6_description_key_strings_other", code: 6).localizedDescription
    let read = values.map { NSError(domain: "probe.NSError.p6_description_key_strings_other", code: 6, userInfo: [NSLocalizedDescriptionKey: $0]).localizedDescription }
    r.record("returned_unchanged", zip(values, read).map { $0 == $1 })
    r.record("returned_default", read.map { $0 == plain })
}
