// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_number_from_unconfigured(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("integer", f.number(from: "42")?.doubleValue)
    r.record("fraction", f.number(from: "42.75")?.doubleValue)
    r.record("grouped", f.number(from: "1,234")?.doubleValue)
    r.record("negative", f.number(from: "-7")?.doubleValue)
}
