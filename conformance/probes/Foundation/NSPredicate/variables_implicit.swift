// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_implicit(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSPredicate(format: "a == $v")
    r.record("format", predicate.predicateFormat)
}
