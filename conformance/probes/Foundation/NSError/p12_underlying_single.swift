// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_underlying_single(_ r: Recorder) {
    let inner = NSError(domain: "probe.NSError.p12_underlying_single", code: 1)
    let e = NSError(domain: "probe.NSError.p12_underlying_single", code: 12, userInfo: [NSUnderlyingErrorKey: inner])
    let list = e.underlyingErrors
    r.record("codes", list.map { ($0 as NSError).code })
    r.record("identical", list.map { ($0 as NSError) === inner })
}
