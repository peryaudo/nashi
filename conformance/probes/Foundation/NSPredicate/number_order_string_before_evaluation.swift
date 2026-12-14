// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_order_string_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "a < 2")
    r.record("format", predicate.predicateFormat)
}
