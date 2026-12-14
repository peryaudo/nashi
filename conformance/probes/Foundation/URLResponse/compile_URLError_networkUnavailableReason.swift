// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_networkUnavailableReason(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError, URLError.NetworkUnavailableReason?> = \URLError.networkUnavailableReason
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
