// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_url_relativeTo(_ r: Recorder) {
    let o = NSURLComponents(string: "b")!
    let base = URL(string: "https://h/a/")!
    let u = o.url(relativeTo: base)
    r.record("absolute", u?.absoluteString)
    r.record("relative", u?.relativeString)
    r.record("plain", o.url?.absoluteString)
}
