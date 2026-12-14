// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_Code_serverCertificateUntrusted(_ r: Recorder) {
    func checkDeclaration() {
        let _: URLError.Code = URLError.Code.serverCertificateUntrusted
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
