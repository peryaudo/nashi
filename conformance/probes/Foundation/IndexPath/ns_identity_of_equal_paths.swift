// SPDX-License-Identifier: Apache-2.0
// whether equal paths are one shared object.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_identity_of_equal_paths(_ r: Recorder) {
    r.record("one", NSIndexPath(index: 1) === NSIndexPath(index: 1))
    let x = NSIndexPath(indexes: [1, 2], length: 2)
    let y = NSIndexPath(indexes: [1, 2], length: 2)
    r.record("two", x === y)
    r.record("empty", NSIndexPath() === NSIndexPath())
}
