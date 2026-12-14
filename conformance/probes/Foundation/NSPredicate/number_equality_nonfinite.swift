// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_equality_nonfinite(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == 2")
    let operands = [-Double.infinity, Double.infinity, Double.nan, 1.0, 2.0, 3.0]
    r.record("matches", operands.map { predicate.evaluate(with: NSNumber(value: $0)) })
}
