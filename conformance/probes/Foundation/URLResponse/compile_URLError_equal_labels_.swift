// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLError_equal_labels_(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLError, URLError) -> Bool = (==)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
