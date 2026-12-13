// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLComponents_members_init_url_resolving_false(_ r: Recorder) {
    let u = URL(string: "b", relativeTo: URL(string: "https://h/a/"))!
    r.record("string", NSURLComponents(url: u, resolvingAgainstBaseURL: false)?.string)
}
