// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_NetworkUnavailableReason_init_labels_rawValue(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Int) -> URLError.NetworkUnavailableReason? = URLError.NetworkUnavailableReason.init(rawValue:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
