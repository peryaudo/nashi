// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_compile_HTTPCookieStorage_cookieAcceptPolicy(_ r: Recorder) {
    let key: ReferenceWritableKeyPath<HTTPCookieStorage, HTTPCookie.AcceptPolicy> = \HTTPCookieStorage.cookieAcceptPolicy
    _ = key
    r.record("compiled", true)
}
