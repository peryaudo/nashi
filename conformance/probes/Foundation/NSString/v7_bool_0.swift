// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v7_bool_0(_ r: Recorder) {
    let text: String = "0"
    let bridged = text as NSString
    r.record("boolValue", bridged.boolValue)
}
