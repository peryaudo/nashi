// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_underlying_both_other(_ r: Recorder) {
    let single = NSError(domain: "probe.NSError.p12_underlying_both_other", code: 30)
    let a = NSError(domain: "probe.NSError.p12_underlying_both_other", code: 20)
    let b = NSError(domain: "probe.NSError.p12_underlying_both_other", code: 10)
    let e = NSError(domain: "probe.NSError.p12_underlying_both_other", code: 12, userInfo: [NSUnderlyingErrorKey: single, NSMultipleUnderlyingErrorsKey: [a, b]])
    let list = e.underlyingErrors
    let objects = [single, a, b]
    r.record("codes", list.map { ($0 as NSError).code })
    r.record("identical_to_index", list.map { item in objects.firstIndex { ($0 as NSError) === (item as NSError) } ?? -1 })
}
