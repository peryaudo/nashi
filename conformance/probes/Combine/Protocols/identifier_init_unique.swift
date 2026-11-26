// SPDX-License-Identifier: Apache-2.0
// Two identifiers made by init() differ.
import Combine
import ProbeKit

func probe_Combine_Protocols_identifier_init_unique(_ r: Recorder) {
    let a = CombineIdentifier()
    let b = CombineIdentifier()
    r.record("equal", a == b)
}
