// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSessionUploadTask_Hashable(_ r: Recorder) {
    func check<T: Hashable>(_: T.Type) {}
    check(URLSessionUploadTask.self)
    r.record("compiled", true)
}
