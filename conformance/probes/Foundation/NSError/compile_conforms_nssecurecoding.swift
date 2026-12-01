// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_conforms_nssecurecoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSError.self))
}
