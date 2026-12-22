// SPDX-License-Identifier: Apache-2.0
// Which values answer the data identifier.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_granite_sparrow_orchard(_ r: Recorder) {
    func isData(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFDataGetTypeID()
    }
    r.record("slice", isData(Data([1, 2, 3, 4])[2...]))
    r.record("mutable_length", isData(NSMutableData(length: 3)!))
    r.record("null", isData(NSNull()))
    r.record("date", isData(Date(timeIntervalSinceReferenceDate: 5)))
    r.record("empty_string", isData(""))
}
