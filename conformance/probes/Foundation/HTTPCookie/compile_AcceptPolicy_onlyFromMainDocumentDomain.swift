// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_AcceptPolicy_onlyFromMainDocumentDomain(_ r: Recorder) {
    let value: HTTPCookie.AcceptPolicy = .onlyFromMainDocumentDomain
    _ = value
    r.record("compiled", true)
}
