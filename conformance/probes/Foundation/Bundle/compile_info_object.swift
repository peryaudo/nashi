// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_info_object(_ r: Recorder) {
    let _: (Bundle, String) -> Any? = { $0.object(forInfoDictionaryKey: $1) }
    r.record("compiles", true)
}
