// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_standardized_relative_up_to_empty_other(_ r: Recorder) {
    guard let u = URL(string: "x/y/../..") else {
        r.record("parsed", false)
        return
    }
    let v = u.standardized
    r.record("relativeString", v.relativeString)
    r.record("absoluteString", v.absoluteString)
    r.record("baseString", v.baseURL?.absoluteString)
}
