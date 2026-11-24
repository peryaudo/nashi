// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_fragment_method_false_relative_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://u:p@h.example:81/a/b?bq#bf") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c?x#y", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.fragment(percentEncoded: false))
}
