// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g7_interpolation(_ r: Recorder) {
    let x = NSRange(location: 3, length: 4)
    r.record("interpolated", "\(x)")
    r.record("equals_description", "\(x)" == x.description)
}
