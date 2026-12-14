// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_compile_URLSession_flush_async(_ r: Recorder) {
    func check(_ value: URLSession) async {
        await value.flush()
    }
    _ = check
    r.record("compiled", true)
}
