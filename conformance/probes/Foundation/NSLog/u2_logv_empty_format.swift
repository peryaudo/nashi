// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with the empty format and an empty argument list.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u2_logv_empty_format(_ r: Recorder) {
    let value = withVaList([]) { list -> Int in
        NSLogv("", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
