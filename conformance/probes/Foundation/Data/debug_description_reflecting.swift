// SPDX-License-Identifier: Apache-2.0
// Interaction: String(reflecting:) of a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_debug_description_reflecting(_ r: Recorder) {
    r.record("reflecting", String(reflecting: Data([1, 2])))
}
