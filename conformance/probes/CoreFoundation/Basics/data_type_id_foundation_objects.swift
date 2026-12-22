// SPDX-License-Identifier: Apache-2.0
// U4: NSData and NSMutableData, empty and not.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_data_type_id_foundation_objects(_ r: Recorder) {
    func isData(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFDataGetTypeID()
    }
    r.record("data_empty", isData(NSData()))
    r.record("data_filled", isData(NSData(data: Data([4, 5]))))
    r.record("mutable_empty", isData(NSMutableData()))
    r.record("mutable_filled", isData(NSMutableData(data: Data([6]))))
}
