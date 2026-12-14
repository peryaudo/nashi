// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_loadInPlaceFileRepresentation_forTypeIdentifier_completionHandler(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: Progress = p.loadInPlaceFileRepresentation(forTypeIdentifier: "public.data") { _, _, _ in }
    }
    _ = check
    r.record("compiled", true)
}
