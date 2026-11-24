// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_minimum_default(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("unconfiguredIsNil", f.minimum == nil)
    f.numberStyle = .decimal
    r.record("decimalIsNil", f.minimum == nil)
}
