// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k1_fastestEncoding_uint(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let v: UInt = ns("abc").fastestEncoding
    r.record("is_uint", v == ns("abc").fastestEncoding)
}
