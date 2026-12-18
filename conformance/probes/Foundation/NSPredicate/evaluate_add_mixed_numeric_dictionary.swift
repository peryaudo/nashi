// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_add_mixed_numeric_dictionary(_ r: Recorder) {
    let predicate = NSPredicate(format: "quantity + 4 == 11")
    let objects: [Any?] = [["quantity": 6], ["quantity": 7.0], ["quantity": -5]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
