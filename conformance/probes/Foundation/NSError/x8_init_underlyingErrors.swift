// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x8_init_underlyingErrors(_ r: Recorder) {
    r.record("before", true)
    let e = NSError()
    r.record("underlyingErrors_count", e.underlyingErrors.count)
}
