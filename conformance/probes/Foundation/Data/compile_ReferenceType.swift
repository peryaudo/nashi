// SPDX-License-Identifier: Apache-2.0
// Compile probe: the reference type of Data is NSData.
import Foundation
import ProbeKit

func probe_Foundation_Data_compile_ReferenceType(_ r: Recorder) {
    let t: NSData.Type = Data.ReferenceType.self
    _ = t
    r.record("compiles", true)
}
