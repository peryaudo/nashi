// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:DataProtocol in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_dataprotocol_other(_ r: Recorder) {
    let f: [any DataProtocol.Type] = [NSMutableData.self]
    r.record("count", f.count)
}
