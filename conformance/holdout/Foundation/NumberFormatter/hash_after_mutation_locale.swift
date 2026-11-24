// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_hash_after_mutation_locale(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    let set: Set<NumberFormatter> = [f]
    f.locale = Locale(identifier: "de_DE")
    f.maximumFractionDigits = 4
    r.record("stillContained", set.contains(f))
}
