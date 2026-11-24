// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_components_from_url_match_parts(_ r: Recorder) {
    guard let u = URL(string: "https://us%20er:pa%3Ass@example.com:8443/p%20a/t%2Fh;v=1?q=a%20b&r=%26#fr%20ag%2F") else {
        r.record("parsed", false)
        return
    }
    let c = URLComponents(url: u, resolvingAgainstBaseURL: false)
    r.record("sameHost", c?.host == u.host(percentEncoded: false))
    r.record("samePath", c?.path == u.path(percentEncoded: false))
    r.record("sameQuery", c?.percentEncodedQuery == u.query(percentEncoded: true))
    r.record("sameString", c?.string == u.absoluteString)
}
