// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_null_key_4_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "a BEGINSWITH 'x'")
    r.record("format", predicate.predicateFormat)
}
