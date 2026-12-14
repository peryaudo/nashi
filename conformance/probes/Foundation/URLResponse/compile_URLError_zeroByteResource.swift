// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_zeroByteResource(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.Code = URLError.zeroByteResource
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
