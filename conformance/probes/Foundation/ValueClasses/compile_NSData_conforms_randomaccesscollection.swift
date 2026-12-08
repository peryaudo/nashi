// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData:RandomAccessCollection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_conforms_randomaccesscollection(_ r: Recorder) {
    func require<T: RandomAccessCollection>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.self))
}
