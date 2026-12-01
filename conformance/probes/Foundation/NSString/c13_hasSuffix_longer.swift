// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_c13_hasSuffix_longer(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    r.record("hasSuffix", ns("lo").hasSuffix("hello"))
}
