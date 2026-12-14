// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_BackgroundTaskCancelledReason_RawRepresentable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: RawRepresentable>(_ type: T.Type) {}
        require(URLError.BackgroundTaskCancelledReason.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
