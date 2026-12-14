// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PredicateKVCAbsentObject: NSObject {
    @objc var number: Int = 7
}

func probe_Foundation_NSPredicate_kvc_object_undefined(_ r: Recorder) {
    let object = PredicateKVCAbsentObject()
    let predicate = NSPredicate(format: "absent == 7")
    r.record("before", true)
    r.record("matches", predicate.evaluate(with: object))
}
