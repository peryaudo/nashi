// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream.init(toBuffer:capacity:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_OutputStream_init_toBuffer_capacity(_ r: Recorder) {
    let f: (UnsafeMutablePointer<UInt8>, Int) -> OutputStream = OutputStream.init(toBuffer:capacity:)
    _ = f
    r.record("compiled", true)
}
