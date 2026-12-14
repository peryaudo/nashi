// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_constrained(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.NetworkUnavailableReason = URLError.NetworkUnavailableReason.constrained
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
