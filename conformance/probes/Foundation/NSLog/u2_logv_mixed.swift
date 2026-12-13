// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with an object, an integer and a Double in one list.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u2_logv_mixed(_ r: Recorder) {
    let value = withVaList(["k" as NSString, Int32(-1), 0.25]) { list -> Int in
        NSLogv("%@=%d (%f)\n", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
