// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_distinguishedNames(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> [Data]? = { $0.distinguishedNames }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
