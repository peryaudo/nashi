// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_downloadTaskResumeData(_ r: Recorder) {
    func checkDeclaration() {
        let _: KeyPath<URLError, Data?> = \URLError.downloadTaskResumeData
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
