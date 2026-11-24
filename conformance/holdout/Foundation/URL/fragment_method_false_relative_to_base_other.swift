// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_fragment_method_false_relative_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://bu:bp@base.example:444/x/y/z?bq2#bf2") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../d", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.fragment(percentEncoded: false))
}
