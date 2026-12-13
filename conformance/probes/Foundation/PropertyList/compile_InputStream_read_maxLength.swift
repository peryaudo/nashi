// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream.read(_:maxLength:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_InputStream_read_maxLength(_ r: Recorder) {
    let f: (InputStream) -> (UnsafeMutablePointer<UInt8>, Int) -> Int = InputStream.read(_:maxLength:)
    _ = f
    r.record("compiled", true)
}
