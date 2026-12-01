// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_g11_negative_make(_ r: Recorder) {
    r.record("location", NSMakeRange(-1, 0).location)
}
