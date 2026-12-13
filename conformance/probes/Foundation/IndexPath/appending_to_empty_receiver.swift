// SPDX-License-Identifier: Apache-2.0
// appending to the empty path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_appending_to_empty_receiver(_ r: Recorder) {
    let base = IndexPath()
    r.record("element", Array(base.appending(3)))
    r.record("path", Array(base.appending(IndexPath(indexes: [3, 4, 5]))))
    r.record("array", Array(base.appending([])))
}
