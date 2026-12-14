// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionTask_copy_with(_ r: Recorder) {
    func check(_ value: URLSessionTask, _ zone: NSZone?) {
        let _: Any = value.copy(with: zone)
    }
    _ = check
    r.record("compiled", true)
}
