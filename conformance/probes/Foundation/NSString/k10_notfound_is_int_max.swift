// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_k10_notfound_is_int_max(_ r: Recorder) {
    r.record("equal", NSNotFound == Int.max)
}
