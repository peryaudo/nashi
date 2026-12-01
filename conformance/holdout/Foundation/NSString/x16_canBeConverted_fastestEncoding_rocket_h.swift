// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x16_canBeConverted_fastestEncoding_rocket_h(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let x = ns("\u{1F680}")
    r.record("canBeConverted", x.canBeConverted(to: x.fastestEncoding))
}
