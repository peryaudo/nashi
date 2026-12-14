// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_between_scalar_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF BETWEEN 2")
    r.record("format", predicate.predicateFormat)
}
