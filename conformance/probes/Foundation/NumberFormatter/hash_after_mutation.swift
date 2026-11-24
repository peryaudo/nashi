// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_hash_after_mutation(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let set: Set<NumberFormatter> = [f]
    f.numberStyle = .percent
    r.record("stillContained", set.contains(f))
}
