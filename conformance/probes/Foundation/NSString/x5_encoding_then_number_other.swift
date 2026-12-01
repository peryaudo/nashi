// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_x5_encoding_then_number_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let d = ns("-1234").data(using: NSUTF16StringEncoding)
    let back = d.flatMap { NSString(data: $0, encoding: NSUTF16StringEncoding) }
    r.record("back_nil", back == nil)
    r.record("integerValue", back?.integerValue ?? -1)
}
