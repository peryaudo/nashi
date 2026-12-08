// SPDX-License-Identifier: Apache-2.0
// F6: fileURL(withPath:isDirectory:relativeTo:) with a base.
import Foundation
import ProbeKit

func probe_Foundation_NSURL_f6_class_absolute_path_with_base(_ r: Recorder) {
    guard let base = URL(string: "file:///nashi/a/") else {
        r.record("unwrapped_base", false)
        return
    }
    let u = NSURL.fileURL(withPath: "/x/y", isDirectory: false, relativeTo: base)
    r.record("relativeString", u.relativeString)
    r.record("absoluteString", u.absoluteString)
    r.record("baseURL_isNil", u.baseURL == nil)
    r.record("base_absoluteString", u.baseURL?.absoluteString)
}
