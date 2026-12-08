// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSData.subdata(with:) in another form than the public compile probe.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSData_subdata_with_other(_ r: Recorder) {
    let f: (NSData) -> (NSRange) -> Data = NSData.subdata(with:)
    _ = f
    r.record("compiled", true)
}
