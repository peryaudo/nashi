// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x5_init_code(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    r.record("code", e.code)
}
