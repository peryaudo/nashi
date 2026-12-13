// SPDX-License-Identifier: Apache-2.0
// Compile probe of UserDefaults: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_UserDefaults(_ r: Recorder) {
    let type: AnyObject.Type = UserDefaults.self
    _ = type
    r.record("compiled", true)
}
