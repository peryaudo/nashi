// SPDX-License-Identifier: Apache-2.0
// Unspecified (N10): the name of Data as text.
import Foundation
import ProbeKit

func probe_Foundation_Data_type_name_data(_ r: Recorder) {
    r.record("data", String(reflecting: Data.self))
}
