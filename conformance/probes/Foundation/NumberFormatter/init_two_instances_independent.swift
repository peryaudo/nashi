// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_init_two_instances_independent(_ r: Recorder) {
    let a = NumberFormatter()
    a.locale = Locale(identifier: "en_US")
    let b = NumberFormatter()
    b.locale = Locale(identifier: "en_US")
    a.numberStyle = .percent
    r.record("a", a.string(from: 0.5))
    r.record("b", b.string(from: 0.5))
}
