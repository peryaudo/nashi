// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_init_labels_coder(_ r: Recorder) {
    func checkDeclaration() {
        let _: (NSCoder) -> URLResponse? = URLResponse.init(coder:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
