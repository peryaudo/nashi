// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

enum PE_x7_firstIndex_E: Error, Hashable {
    case a, b, c
}

func probe_Foundation_NSError_x7_firstIndex(_ r: Recorder) {
    let list: [NSError] = [PE_x7_firstIndex_E.a as NSError, PE_x7_firstIndex_E.b as NSError, PE_x7_firstIndex_E.c as NSError]
    r.record("index_b", list.firstIndex(of: PE_x7_firstIndex_E.b as NSError) ?? -1)
    r.record("index_c", list.firstIndex(of: PE_x7_firstIndex_E.c as NSError) ?? -1)
}
