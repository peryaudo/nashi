// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_invalid_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "SELF MATCHES '('")
    r.record("format", predicate.predicateFormat)
}
