// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_loadObject_ofClass_completionHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: Progress = p.loadObject(ofClass: NSString.self) { (_: (any NSItemProviderReading)?, _: (any Error)?) in }
    }
    _ = check
    r.record("compiled", true)
}
