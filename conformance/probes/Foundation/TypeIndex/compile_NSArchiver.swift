// SPDX-License-Identifier: Apache-2.0
// Probe of NSArchiver: the class is unavailable to iOS code; records whether the runtime has it.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSArchiver(_ r: Recorder) {
    r.record("present", NSClassFromString("NSArchiver") != nil)
}
