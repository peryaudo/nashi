// SPDX-License-Identifier: Apache-2.0
// U2: NSLogv with %@ and an NSString.
import Foundation
import ProbeKit

func probe_Foundation_NSLog_u2_logv_object(_ r: Recorder) {
    let value = withVaList(["x" as NSString]) { list -> Int in
        NSLogv("%@", list)
        return 7
    }
    r.record("returned", true)
    r.record("closure_value", value)
}
