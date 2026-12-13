// SPDX-License-Identifier: Apache-2.0
// Compile probe of StreamDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_StreamDelegate(_ r: Recorder) {
    func check<T: StreamDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
