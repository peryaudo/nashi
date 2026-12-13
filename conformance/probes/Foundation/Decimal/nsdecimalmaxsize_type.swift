// SPDX-License-Identifier: Apache-2.0
// NSDecimalMaxSize in Int32 arithmetic.
import Foundation
import ProbeKit

func probe_Foundation_Decimal_nsdecimalmaxsize_type(_ r: Recorder) {
    let size: Int32 = NSDecimalMaxSize
    r.record("doubled", Int(size * 2))
}
