// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_literal_token(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF == '$item'")
    r.record("format", predicate.predicateFormat)
}
