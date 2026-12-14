// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_block(_ r: Recorder) {
    let predicate = NSPredicate { _, _ in true }
    r.record("format", predicate.predicateFormat)
    r.record("description", predicate.description)
    r.record("debugDescription", predicate.debugDescription)
}
