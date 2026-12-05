// SPDX-License-Identifier: Apache-2.0
// V1: value(forKey:) on an empty array: the count of the answer.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_v1_value_forKey_empty(_ r: Recorder) {
    let v = NSArray().value(forKey: "n")
    r.record("count", (v as? NSArray)?.count)
}
