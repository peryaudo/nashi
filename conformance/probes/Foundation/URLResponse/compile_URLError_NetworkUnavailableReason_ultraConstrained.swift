// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_ultraConstrained(_ r: Recorder) {
    func checkDeclaration() {
        if #available(iOS 26.1, macOS 26.1, *) {
            let _: URLError.NetworkUnavailableReason = URLError.NetworkUnavailableReason.ultraConstrained
        }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
