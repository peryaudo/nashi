// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_nested_compound(_ r: Recorder) {
    let predicate = NSPredicate(format: "(a == 4 OR b == 5) AND c == 6")
    r.record("format", predicate.predicateFormat)
}
