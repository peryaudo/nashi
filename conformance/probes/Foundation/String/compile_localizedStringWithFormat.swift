// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_localizedStringWithFormat(_ r: Recorder) {
    let reference: (String, any CVarArg...) -> String = String.localizedStringWithFormat(_:_:)
    _ = reference

    r.record("compiled", true)
}
