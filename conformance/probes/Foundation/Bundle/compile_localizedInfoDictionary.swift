// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_localizedInfoDictionary(_ r: Recorder) {
    let _: (Bundle) -> [String: Any]? = { $0.localizedInfoDictionary }
    r.record("compiles", true)
}
