// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_defaultDate_default(_ r: Recorder) {
    let f = DateFormatter()
    r.record("isNil", f.defaultDate == nil)
}
