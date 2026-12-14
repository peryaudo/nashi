// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_registerObject_visibility(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        p.registerObject("probe" as NSString, visibility: .all)
    }
    _ = check
    r.record("compiled", true)
}
