// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_maximumSignificantDigits_default(_ r: Recorder) {
    let f = NumberFormatter()
    r.record("value", f.maximumSignificantDigits)
}
