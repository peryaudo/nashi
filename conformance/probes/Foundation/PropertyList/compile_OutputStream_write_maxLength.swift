// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream.write(_:maxLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_OutputStream_write_maxLength(_ r: Recorder) {
    let f: (OutputStream) -> (UnsafePointer<UInt8>, Int) -> Int = OutputStream.write(_:maxLength:)
    _ = f
    r.record("compiled", true)
}
