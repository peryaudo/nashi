// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_type_SearchDirection(_ r: Recorder) {
    let type: Calendar.SearchDirection.Type = Calendar.SearchDirection.self
    _ = type
    r.record("compiled", true)
}
