// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData:Collection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_conforms_collection(_ r: Recorder) {
    func require<T: Collection>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.self))
}
