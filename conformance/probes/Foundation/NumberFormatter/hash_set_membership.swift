// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_hash_set_membership(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let other = NumberFormatter()
    let set: Set<NumberFormatter> = [f, f, other]
    r.record("containsFirst", set.contains(f))
    r.record("countAtMostTwo", set.count <= 2)
    r.record("countAtLeastOne", set.count >= 1)
}
