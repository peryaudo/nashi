// SPDX-License-Identifier: Apache-2.0
// U4: values that are no data.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_data_type_id_other_values(_ r: Recorder) {
    func isData(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFDataGetTypeID()
    }
    r.record("string", isData("bytes"))
    r.record("number", isData(3))
    r.record("boolean", isData(true))
    r.record("dictionary", isData(["a": 1] as [String: Int]))
    r.record("array", isData([1, 2] as [Int]))
}
