// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_infoDictionary(_ r: Recorder) {
    let _: (Bundle) -> [String: Any]? = { $0.infoDictionary }
    r.record("compiles", true)
}
