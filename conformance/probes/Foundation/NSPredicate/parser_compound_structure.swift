// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_compound_structure(_ r: Recorder) {
    for format in ["a == 1 AND b == 2 AND c == 3", "NOT NOT a == 1", "TRUEPREDICATE"] {
        let predicate = NSPredicate(format: format)
        r.record(format, (predicate as? NSCompoundPredicate)?.subpredicates.count)
    }
}
