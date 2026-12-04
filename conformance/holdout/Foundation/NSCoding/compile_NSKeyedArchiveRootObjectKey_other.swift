// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyedArchiveRootObjectKey, in another form than the public probe compile_NSKeyedArchiveRootObjectKey.
import Foundation
import ProbeKit

func probe_Foundation_NSCoding_compile_NSKeyedArchiveRootObjectKey_other(_ r: Recorder) {
    let value = NSKeyedArchiveRootObjectKey
    let typed: String = value
    _ = typed
    r.record("compiled", true)
}
