// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_expensive(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.NetworkUnavailableReason = URLError.NetworkUnavailableReason.expensive
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
