// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with two integers.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_h_logv_two(_ r: Recorder) {
    let value = withVaList([Int32(1), Int32(2)]) { list -> Int in
        NSLogv("%d+%d", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
