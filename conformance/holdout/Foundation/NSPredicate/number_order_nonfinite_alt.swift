// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_order_nonfinite_alt(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF < -4")
    let operands = [-Double.infinity, Double.infinity, Double.nan, -5.0, -4.0, -3.0]
    r.record("matches", operands.map { predicate.evaluate(with: NSNumber(value: $0)) })
}
