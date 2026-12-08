// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:BidirectionalCollection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_bidirectionalcollection(_ r: Recorder) {
    func require<T: BidirectionalCollection>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
