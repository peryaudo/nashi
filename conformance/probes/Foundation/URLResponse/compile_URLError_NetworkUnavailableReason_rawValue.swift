// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError.NetworkUnavailableReason, Int> = \URLError.NetworkUnavailableReason.rawValue
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
