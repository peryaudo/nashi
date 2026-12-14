// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_value_initializers(_ r: Recorder) {
    for value in [true, false] {
        let predicate = NSPredicate(value: value)
        r.record(String(value), predicate.predicateFormat)
    }
}
