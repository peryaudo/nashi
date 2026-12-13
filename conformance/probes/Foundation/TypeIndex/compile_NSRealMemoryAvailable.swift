// SPDX-License-Identifier: Apache-2.0
// Probe of NSRealMemoryAvailable(): unavailable to iOS code; records only that the probe ran.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSRealMemoryAvailable(_ r: Recorder) {
    r.record("ran", true)
}
