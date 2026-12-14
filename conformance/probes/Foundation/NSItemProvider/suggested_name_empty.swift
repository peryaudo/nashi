// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_suggested_name_empty(_ r: Recorder) {
    let p = NSItemProvider()
    p.suggestedName = ""
    r.record("name", p.suggestedName)
}
