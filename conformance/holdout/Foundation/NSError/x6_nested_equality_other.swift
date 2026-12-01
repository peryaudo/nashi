// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_x6_nested_equality_other(_ r: Recorder) {
    let d = "probe.NSError.x6_nested_equality_other"
    func outer(_ inner: NSError) -> NSError { NSError(domain: d, code: 6, userInfo: [NSUnderlyingErrorKey: inner]) }
    r.record("inner_equal", outer(NSError(domain: d, code: -4)) == outer(NSError(domain: d, code: -4)))
    r.record("inner_differ", outer(NSError(domain: d, code: -4)) == outer(NSError(domain: d, code: 40)))
}
