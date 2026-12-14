// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_number_greater_nonfinite_pairs(_ r: Recorder) {
    let predicate = NSPredicate(format: "lhs > rhs")
    let operands = [
        ("nan", NSNumber(value: Double.nan)),
        ("negativeInfinity", NSNumber(value: -Double.infinity)),
        ("positiveInfinity", NSNumber(value: Double.infinity)),
    ]
    for (leftName, lhs) in operands {
        for (rightName, rhs) in operands {
            let matches = predicate.evaluate(with: ["lhs": lhs, "rhs": rhs])
            r.record("\(leftName)_\(rightName)", matches)
        }
    }
}
