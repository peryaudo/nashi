// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x5_init_userInfo_count(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    r.record("userInfo_count", e.userInfo.count)
}
