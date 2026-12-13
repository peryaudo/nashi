// SPDX-License-Identifier: Apache-2.0
// Compile probe of the capitalised label of NSUUID.init(UUIDString:): may Swift code call it?
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_capital_string(_ r: Recorder) {
    let o: NSUUID? = NSUUID(UUIDString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
    _ = o
    r.record("compiles", true)
}
