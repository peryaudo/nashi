// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_registerItem_forTypeIdentifier_loadHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        p.registerItem(forTypeIdentifier: "public.text") { _, _, _ in }
    }
    _ = check
    r.record("compiled", true)
}
