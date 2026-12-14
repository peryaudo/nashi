// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_conf_URLSessionDownloadTask_CustomDebugStringConvertible(_ r: Recorder) {
    func check<T: CustomDebugStringConvertible>(_: T.Type) {}
    check(URLSessionDownloadTask.self)
    r.record("compiled", true)
}
