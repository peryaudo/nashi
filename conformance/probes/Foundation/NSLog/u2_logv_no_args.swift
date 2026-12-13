// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with an empty argument list.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u2_logv_no_args(_ r: Recorder) {
    let value = withVaList([]) { list -> Int in
        NSLogv("no args", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
