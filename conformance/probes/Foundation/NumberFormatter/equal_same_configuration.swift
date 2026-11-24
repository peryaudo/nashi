// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_equal_same_configuration(_ r: Recorder) {
    let a = NumberFormatter()
    a.locale = Locale(identifier: "en_US")
    a.numberStyle = .decimal
    let b = NumberFormatter()
    b.locale = Locale(identifier: "en_US")
    b.numberStyle = .decimal
    r.record("equal", a == b)
    r.record("hashesEqual", a.hash == b.hash)
}
