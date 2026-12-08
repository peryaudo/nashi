// SPDX-License-Identifier: Apache-2.0
// C8: init(objects:) with no argument: count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_c8_objects_none(_ r: Recorder) {
    let make: (Any...) -> NSSet = NSSet.init(objects:)
    let s = make()
    r.record("count", s.count)
}
