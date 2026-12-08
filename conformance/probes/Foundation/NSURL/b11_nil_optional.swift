// SPDX-License-Identifier: Apache-2.0
// B11: a nil URL? bridged to NSURL?.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_b11_nil_optional(_ r: Recorder) {
    let u: URL? = nil
    let n = u as NSURL?
    r.record("isNil", n == nil)
}
