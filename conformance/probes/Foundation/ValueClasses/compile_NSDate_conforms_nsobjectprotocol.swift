// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate:NSObjectProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_conforms_nsobjectprotocol(_ r: Recorder) {
    func require<T: NSObjectProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSDate.self))
}
