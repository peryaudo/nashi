// SPDX-License-Identifier: Apache-2.0
// B13: a Swift set cast as NSSet as? NSCountedSet: is nil.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b13_swift_set_as_counted(_ r: Recorder) {
    let v: Set<String> = ["a"]
    let s: AnyObject = v as NSSet
    r.record("is_nil", (s as? NSCountedSet) == nil)
}
