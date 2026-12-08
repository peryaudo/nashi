// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.WritingOptions:Sendable in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_WritingOptions_conforms_sendable_other(_ r: Recorder) {
    let f: [any Sendable.Type] = [NSData.WritingOptions.self]
    r.record("count", f.count)
}
