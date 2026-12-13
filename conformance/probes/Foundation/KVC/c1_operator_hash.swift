// SPDX-License-Identifier: Apache-2.0
// C1: equal operators hash alike and work as set members.
import Foundation
import ProbeKit

func probe_Foundation_KVC_c1_operator_hash(_ r: Recorder) {
    let a = NSKeyValueOperator.maximumKeyValueOperator
    let b = NSKeyValueOperator(rawValue: a.rawValue)
    r.record("hash_equal", a.hashValue == b.hashValue)
    r.record("set_count", Set([a, b, NSKeyValueOperator.minimumKeyValueOperator]).count)
}
