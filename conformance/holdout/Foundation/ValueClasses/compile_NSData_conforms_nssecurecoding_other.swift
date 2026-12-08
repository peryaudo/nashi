// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData:NSSecureCoding in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_conforms_nssecurecoding_other(_ r: Recorder) {
    let f: [any NSSecureCoding.Type] = [NSData.self]
    r.record("count", f.count)
}
