// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_loadItem_forTypeIdentifier_options_completionHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        p.loadItem(forTypeIdentifier: "public.data", options: nil, completionHandler: nil)
    }
    _ = check
    r.record("compiled", true)
}
