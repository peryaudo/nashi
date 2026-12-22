// SPDX-License-Identifier: Apache-2.0
// U4: Swift Data, empty and not, as CFTypeRef.
import Foundation
import CoreFoundation
import ProbeKit

func probe_CoreFoundation_Basics_data_type_id_swift_data(_ r: Recorder) {
    func isData(_ value: Any) -> Bool {
        CFGetTypeID(value as CFTypeRef) == CFDataGetTypeID()
    }
    r.record("empty", isData(Data()))
    r.record("short", isData(Data([1, 2, 3])))
    r.record("long", isData(Data(repeating: 9, count: 1000)))
}
