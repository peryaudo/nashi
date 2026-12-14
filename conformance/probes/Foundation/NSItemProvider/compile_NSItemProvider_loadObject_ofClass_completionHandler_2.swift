// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_loadObject_ofClass_completionHandler_2(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: Progress = p.loadObject(ofClass: String.self) { (_: String?, _: (any Error)?) in }
    }
    _ = check
    r.record("compiled", true)
}
