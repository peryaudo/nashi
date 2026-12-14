// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_missing_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == $v")
    r.record("format", predicate.predicateFormat)
}
