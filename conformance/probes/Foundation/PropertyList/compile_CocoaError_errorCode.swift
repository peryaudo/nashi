// SPDX-License-Identifier: Apache-2.0
// Compile probe of CocoaError.errorCode: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_compile_CocoaError_errorCode(_ r: Recorder) {
    let k: KeyPath<CocoaError, Int> = \.errorCode
    _ = k
    r.record("compiled", true)
}
