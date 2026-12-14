// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_number_representation(_ r: Recorder) {
    for literal in ["1", "1.0", "1e3", "0x10", "-1", "9999999999999999999"] {
        let predicate = NSPredicate(format: "SELF == " + literal)
        let number = (predicate as? NSComparisonPredicate)?.rightExpression.constantValue as? NSNumber
        r.record(literal, number.map { String(cString: $0.objCType) } ?? "not a number")
    }
}
