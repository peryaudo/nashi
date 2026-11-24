// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_path_method_true_no_scheme_relative(_ r: Recorder) {
    guard let u = URL(string: "a/b/c") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.path(percentEncoded: true))
}
