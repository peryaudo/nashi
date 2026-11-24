// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_equal_same_configuration_unconfigured(_ r: Recorder) {
    let a = NumberFormatter()
    let b = NumberFormatter()
    r.record("equal", a == b)
    r.record("hashesEqual", a.hash == b.hash)
}
