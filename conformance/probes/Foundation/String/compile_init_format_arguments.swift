// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_init_format_arguments(_ r: Recorder) {
    let reference: (String, [any CVarArg]) -> String = String.init(format:arguments:)
    _ = reference

    r.record("compiled", true)
}
