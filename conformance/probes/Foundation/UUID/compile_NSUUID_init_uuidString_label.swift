// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSUUID.init?(uuidString:) is failable and labeled.
import Foundation
import ProbeKit

func probe_Foundation_UUID_compile_NSUUID_init_uuidString_label(_ r: Recorder) {
    let o: NSUUID? = NSUUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")
    let g: (String) -> NSUUID? = NSUUID.init(uuidString:)
    _ = (o, g)
    r.record("compiles", true)
}
