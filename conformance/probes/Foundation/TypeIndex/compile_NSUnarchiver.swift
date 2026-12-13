// SPDX-License-Identifier: Apache-2.0
// Probe of NSUnarchiver: the class is unavailable to iOS code; records whether the runtime has it.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSUnarchiver(_ r: Recorder) {
    r.record("present", NSClassFromString("NSUnarchiver") != nil)
}
