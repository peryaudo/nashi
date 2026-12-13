// SPDX-License-Identifier: Apache-2.0
// Compile probe of OutputStream.hasSpaceAvailable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_OutputStream_hasSpaceAvailable(_ r: Recorder) {
    let k: KeyPath<OutputStream, Bool> = \.hasSpaceAvailable
    _ = k
    r.record("compiled", true)
}
