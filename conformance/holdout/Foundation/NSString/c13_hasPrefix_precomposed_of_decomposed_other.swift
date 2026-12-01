// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c13_hasPrefix_precomposed_of_decomposed_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("hasPrefix", ns("u\u{308}y").hasPrefix("\u{FC}"))
}
