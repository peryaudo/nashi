// SPDX-License-Identifier: Apache-2.0
// Compile probe for the capitalised NSUUID.init(UUIDString:): the oracle's compiler refuses that
// label (obsoleted in Swift 3), so this compiles the spelling it is renamed to.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_capital_string(_ r: Recorder) {
    let o: NSUUID? = NSUUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
    _ = o
    r.record("compiles", true)
}
