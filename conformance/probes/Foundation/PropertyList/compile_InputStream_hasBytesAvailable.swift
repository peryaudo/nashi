// SPDX-License-Identifier: Apache-2.0
// Compile probe of InputStream.hasBytesAvailable: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_InputStream_hasBytesAvailable(_ r: Recorder) {
    let k: KeyPath<InputStream, Bool> = \.hasBytesAvailable
    _ = k
    r.record("compiled", true)
}
