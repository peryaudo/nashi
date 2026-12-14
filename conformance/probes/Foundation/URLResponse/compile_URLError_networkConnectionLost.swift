// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_networkConnectionLost(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.Code = URLError.networkConnectionLost
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
