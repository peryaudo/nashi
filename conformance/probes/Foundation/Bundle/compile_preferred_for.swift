// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_preferred_for(_ r: Recorder) {
    let _: ([String], [String]?) -> [String] = { Bundle.preferredLocalizations(from: $0, forPreferences: $1) }
    r.record("compiles", true)
}
