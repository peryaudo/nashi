// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_sum_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF.@sum.self == 3")
    r.record("format", predicate.predicateFormat)
}
