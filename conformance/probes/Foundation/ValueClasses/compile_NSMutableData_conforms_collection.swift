// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:Collection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_collection(_ r: Recorder) {
    func require<T: Collection>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
