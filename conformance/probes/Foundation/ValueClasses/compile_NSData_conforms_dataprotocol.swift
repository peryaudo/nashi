// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData:DataProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_conforms_dataprotocol(_ r: Recorder) {
    func require<T: DataProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSData.self))
}
