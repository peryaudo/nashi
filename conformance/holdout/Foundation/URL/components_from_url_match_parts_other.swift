// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_components_from_url_match_parts_other(_ r: Recorder) {
    guard let u = URL(string: "ftp://%41dmin:s%40cret@files.example.org:21/pub%2Fdocs/re%20ad.me?k%3D=v%20v#se%20c") else {
        r.record("parsed", false)
        return
    }
    let c = URLComponents(url: u, resolvingAgainstBaseURL: false)
    r.record("sameHost", c?.host == u.host(percentEncoded: false))
    r.record("samePath", c?.path == u.path(percentEncoded: false))
    r.record("sameQuery", c?.percentEncodedQuery == u.query(percentEncoded: true))
    r.record("sameString", c?.string == u.absoluteString)
}
