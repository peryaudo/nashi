// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_kvc_object_undefined_before_evaluation(_ r: Recorder) {
    let predicate = NSPredicate(format: "absent == 7")
    r.record("format", predicate.predicateFormat)
}
