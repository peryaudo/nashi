// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_numeric_value(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == -2.75")
    r.record("format", predicate.predicateFormat)
}
