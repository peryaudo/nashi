// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x5_init_only(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    withExtendedLifetime(e) { r.record("after", true) }
}
