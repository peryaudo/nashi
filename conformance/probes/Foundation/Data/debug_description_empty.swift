// SPDX-License-Identifier: Apache-2.0
// Boundary: the debugDescription of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_debug_description_empty(_ r: Recorder) {
    r.record("debugDescription", Data().debugDescription)
}
