// SPDX-License-Identifier: Apache-2.0
// T2: description(withLocale: nil) of a set holding 1.5.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_t2_description_locale_nil(_ r: Recorder) {
    let s = NSOrderedSet(array: [NSNumber(value: 1.5)])
    r.record("text", s.description(withLocale: nil))
}
