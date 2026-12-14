// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_localizedString_labels_forStatusCode(_ r: Recorder) {
    func checkDeclaration() {
        let _: (Int) -> String = HTTPURLResponse.localizedString(forStatusCode:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
