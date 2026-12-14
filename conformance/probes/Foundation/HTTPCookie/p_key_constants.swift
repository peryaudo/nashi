// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_p_key_constants(_ r: Recorder) {
    r.record("comment", HTTPCookiePropertyKey.comment.rawValue)
    r.record("commentURL", HTTPCookiePropertyKey.commentURL.rawValue)
    r.record("discard", HTTPCookiePropertyKey.discard.rawValue)
    r.record("domain", HTTPCookiePropertyKey.domain.rawValue)
    r.record("expires", HTTPCookiePropertyKey.expires.rawValue)
    r.record("maximumAge", HTTPCookiePropertyKey.maximumAge.rawValue)
    r.record("name", HTTPCookiePropertyKey.name.rawValue)
    r.record("originURL", HTTPCookiePropertyKey.originURL.rawValue)
    r.record("path", HTTPCookiePropertyKey.path.rawValue)
    r.record("port", HTTPCookiePropertyKey.port.rawValue)
    r.record("sameSitePolicy", HTTPCookiePropertyKey.sameSitePolicy.rawValue)
    r.record("secure", HTTPCookiePropertyKey.secure.rawValue)
    r.record("value", HTTPCookiePropertyKey.value.rawValue)
    r.record("version", HTTPCookiePropertyKey.version.rawValue)
    r.record("setByJavaScript", HTTPCookiePropertyKey.setByJavaScript.rawValue)
}
