// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x16_canBeConverted_smallestEncoding_u_umlaut_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{FC}")
    r.record("canBeConverted", x.canBeConverted(to: x.smallestEncoding))
}
