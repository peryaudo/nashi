// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_fragment_method_false_full_other(_ r: Recorder) {
    guard let u = URL(string: "ftp://%41dmin:s%40cret@files.example.org:21/pub%2Fdocs/re%20ad.me?k%3D=v%20v#se%20c") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.fragment(percentEncoded: false))
}
