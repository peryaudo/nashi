// SPDX-License-Identifier: Apache-2.0
// dropLast of the empty path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_drop_last_empty(_ r: Recorder) {
    let p = IndexPath()
    r.record("indexes", Array(p.dropLast()))
}
