// SPDX-License-Identifier: Apache-2.0
// dump output of a path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_dump_two_indexes(_ r: Recorder) {
    let p: IndexPath = [1, 2]
    var s = ""
    dump(p, to: &s)
    r.record("dump", s)
}
