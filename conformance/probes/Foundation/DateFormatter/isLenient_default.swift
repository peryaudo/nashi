// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_isLenient_default(_ r: Recorder) {
    let f = DateFormatter()
    r.record("isLenient", f.isLenient)
}
