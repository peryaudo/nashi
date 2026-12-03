// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_v7_bool_empty(_ r: Recorder) {
    let text: String = ""
    let bridged = text as NSString
    r.record("boolValue", bridged.boolValue)
}
