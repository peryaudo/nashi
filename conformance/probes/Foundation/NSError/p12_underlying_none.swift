// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_p12_underlying_none(_ r: Recorder) {
    let e = NSError(domain: "probe.NSError.p12_underlying_none", code: 12)
    r.record("count", e.underlyingErrors.count)
}
