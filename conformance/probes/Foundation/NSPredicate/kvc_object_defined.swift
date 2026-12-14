// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class PredicateKVCNumberObject: NSObject {
    @objc var number: Int = 7
}

func probe_Foundation_NSPredicate_kvc_object_defined(_ r: Recorder) {
    let object = PredicateKVCNumberObject()
    let predicate = NSPredicate(format: "number == 7")
    r.record("before", true)
    r.record("matches", predicate.evaluate(with: object))
}
