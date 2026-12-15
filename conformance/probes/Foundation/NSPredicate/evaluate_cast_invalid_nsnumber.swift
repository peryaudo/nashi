// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_cast_invalid_nsnumber(_ r: Recorder) {
    let expression = NSExpression(format: "CAST(value, 'NSNumber')")
    r.record("format", expression.description)
}
