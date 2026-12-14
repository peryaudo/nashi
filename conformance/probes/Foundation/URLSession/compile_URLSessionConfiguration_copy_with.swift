// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSessionConfiguration_copy_with(_ r: Recorder) {
    func check(_ value: URLSessionConfiguration, _ zone: NSZone?) {
        let _: Any = value.copy(with: zone)
    }
    _ = check
    r.record("compiled", true)
}
