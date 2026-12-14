// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_parser_va_list(_ r: Recorder) {
    let predicate = withVaList([7 as Int32, "tag" as NSString]) {
        NSPredicate(format: "a == %d AND b == %@", arguments: $0)
    }
    r.record("format", predicate.predicateFormat)
    r.record("matches", predicate.evaluate(with: ["a": 7, "b": "tag"] as [String: Any]))
}
