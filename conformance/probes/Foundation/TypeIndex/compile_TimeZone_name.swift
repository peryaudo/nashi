// SPDX-License-Identifier: Apache-2.0
// Compile probe of TimeZone through its printed type name.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_TimeZone_name(_ r: Recorder) {
    r.record("name", String(describing: TimeZone.self))
}
