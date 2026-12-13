// SPDX-License-Identifier: Apache-2.0
// collection members of [1].
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_collection_members_single(_ r: Recorder) {
    let p: IndexPath = [1]
    r.record("count", p.count)
    r.record("start", p.startIndex)
    r.record("end", p.endIndex)
    r.record("indices", Array(p.indices))
    r.record("first", p.first)
    r.record("last", p.last)
    r.record("reversed", Array(p.reversed()))
}
