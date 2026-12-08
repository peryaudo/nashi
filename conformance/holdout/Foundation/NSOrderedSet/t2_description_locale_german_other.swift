// SPDX-License-Identifier: Apache-2.0
// T2: description(withLocale: de_DE) of a set holding 2.25.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t2_description_locale_german_other(_ r: Recorder) {
    let s = NSOrderedSet(array: [NSNumber(value: 2.25)])
    r.record("text", s.description(withLocale: Locale(identifier: "de_DE")))
}
