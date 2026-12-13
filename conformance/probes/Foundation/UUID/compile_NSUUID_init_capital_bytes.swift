// SPDX-License-Identifier: Apache-2.0
// Compile probe for the capitalised NSUUID.init(UUIDBytes:): the oracle's compiler refuses that
// label (obsoleted in Swift 3), so this compiles the spelling it is renamed to.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_capital_bytes(_ r: Recorder) {
    let o: NSUUID = NSUUID(uuidBytes: nil)
    _ = o
    r.record("compiles", true)
}
