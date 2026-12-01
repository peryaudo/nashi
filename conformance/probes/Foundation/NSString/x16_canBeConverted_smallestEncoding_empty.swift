// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x16_canBeConverted_smallestEncoding_empty(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("")
    r.record("canBeConverted", x.canBeConverted(to: x.smallestEncoding))
}
