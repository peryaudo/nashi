// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_underlying_empty_array(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p12_underlying_empty_array", code: 12, userInfo: [NSMultipleUnderlyingErrorsKey: [NSError]()])
    r.record("count", e.underlyingErrors.count)
}
