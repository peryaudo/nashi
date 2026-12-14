// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_dataLengthExceedsMaximum(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.Code = URLError.dataLengthExceedsMaximum
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
