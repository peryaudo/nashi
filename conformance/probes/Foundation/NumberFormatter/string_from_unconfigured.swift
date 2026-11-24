// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_string_from_unconfigured(_ r: Recorder) {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    r.record("double", f.string(from: 1234.5678))
    r.record("integer", f.string(from: 42))
    r.record("negative", f.string(from: -0.4))
}
