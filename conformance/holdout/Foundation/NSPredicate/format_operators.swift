// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_format_operators(_ r: Recorder) {
    let predicate = NSPredicate(format: "label CONTAINS[cd] 'CAFÉ'")
    r.record("format", predicate.predicateFormat)
}
