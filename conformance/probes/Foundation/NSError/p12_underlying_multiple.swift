// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_underlying_multiple(_ r: Recorder) {
    let a = NSError(domain: "probe.NSError.p12_underlying_multiple", code: 2)
    let b = NSError(domain: "probe.NSError.p12_underlying_multiple", code: 3)
    let e = NSError(domain: "probe.NSError.p12_underlying_multiple", code: 12, userInfo: [NSMultipleUnderlyingErrorsKey: [a, b]])
    let list = e.underlyingErrors
    r.record("codes", list.map { ($0 as NSError).code })
    r.record("identical", zip(list, [a, b]).map { ($0 as NSError) === $1 })
}
