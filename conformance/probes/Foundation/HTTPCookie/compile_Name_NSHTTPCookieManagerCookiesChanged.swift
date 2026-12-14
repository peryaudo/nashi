// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_Name_NSHTTPCookieManagerCookiesChanged(_ r: Recorder) {
    let value: NSNotification.Name = NSNotification.Name.NSHTTPCookieManagerCookiesChanged
    _ = value
    r.record("compiled", true)
}
