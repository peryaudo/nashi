// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_Name_NSHTTPCookieManagerAcceptPolicyChanged(_ r: Recorder) {
    let value: NSNotification.Name = NSNotification.Name.NSHTTPCookieManagerAcceptPolicyChanged
    _ = value
    r.record("compiled", true)
}
