// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_RawRepresentable(_ r: Recorder) {
    func checkDeclaration() {
        func require<T: RawRepresentable>(_ type: T.Type) {}
        require(URLError.NetworkUnavailableReason.self)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
