// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with one Int32.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u2_logv_int(_ r: Recorder) {
    let value = withVaList([Int32(42)]) { list -> Int in
        NSLogv("%d", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
