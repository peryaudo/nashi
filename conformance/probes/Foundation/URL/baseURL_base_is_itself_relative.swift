// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_baseURL_base_is_itself_relative(_ r: Recorder) {
    guard let base = URL(string: "dir/base") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "leaf", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("relativeString", u.baseURL?.relativeString)
    r.record("baseOfBase", u.baseURL?.baseURL?.absoluteString)
}
