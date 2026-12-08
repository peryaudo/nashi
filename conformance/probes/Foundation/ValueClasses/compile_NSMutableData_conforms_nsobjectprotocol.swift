// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:NSObjectProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
