// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_Code_cannotMoveFile(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.Code = URLError.Code.cannotMoveFile
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
