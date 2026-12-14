// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_compile_URLProtectionSpace_copy_with(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URLProtectionSpace) -> (NSZone?) -> Any = { $0.copy }
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
