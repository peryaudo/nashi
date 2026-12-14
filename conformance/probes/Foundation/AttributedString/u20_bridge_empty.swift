// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u20_bridge_empty(_ r: Recorder) {
    let object = NSAttributedString(AttributedString())
    r.record("length", object.length)
    r.record("text", object.string)
}
