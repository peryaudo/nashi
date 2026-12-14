// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_NSURLErrorServerCertificateNotYetValid(_ r: Recorder) {
    func checkDeclaration() {
        let _: Int = NSURLErrorServerCertificateNotYetValid
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
