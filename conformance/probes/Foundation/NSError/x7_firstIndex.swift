// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_x7_firstIndex_E: Error, Hashable {
    case p(Int)
}

func probe_Foundation_NSError_x7_firstIndex(_ r: Recorder) {
    let list: [NSError] = [PE_x7_firstIndex_E.p(1) as NSError, PE_x7_firstIndex_E.p(2) as NSError, PE_x7_firstIndex_E.p(3) as NSError]
    r.record("same_code", list.map { $0.code == list[0].code })
    r.record("index_p2", list.firstIndex(of: PE_x7_firstIndex_E.p(2) as NSError) ?? -1)
    r.record("index_p3", list.firstIndex(of: PE_x7_firstIndex_E.p(3) as NSError) ?? -1)
}
