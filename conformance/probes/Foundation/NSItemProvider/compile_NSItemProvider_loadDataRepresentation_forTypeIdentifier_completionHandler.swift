// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_loadDataRepresentation_forTypeIdentifier_completionHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: Progress = p.loadDataRepresentation(forTypeIdentifier: "public.data") { _, _ in }
    }
    _ = check
    r.record("compiled", true)
}
