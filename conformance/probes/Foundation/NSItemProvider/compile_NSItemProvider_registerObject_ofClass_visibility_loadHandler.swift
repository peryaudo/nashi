// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_registerObject_ofClass_visibility_loadHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        p.registerObject(ofClass: NSString.self, visibility: .all) { _ in nil }
    }
    _ = check
    r.record("compiled", true)
}
