// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_compile_init_data_encoding(_ r: Recorder) {
    let reference: (Data, String.Encoding) -> String? = String.init(data:encoding:)
    _ = reference

    r.record("compiled", true)
}
