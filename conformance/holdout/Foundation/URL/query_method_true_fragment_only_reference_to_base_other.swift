// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_true_fragment_only_reference_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://base.example/x/y/z?k=v") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "#frag2", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: true))
}
