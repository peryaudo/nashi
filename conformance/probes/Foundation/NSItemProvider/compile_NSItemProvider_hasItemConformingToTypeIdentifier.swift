// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_hasItemConformingToTypeIdentifier(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: (String) -> Bool = p.hasItemConformingToTypeIdentifier
    }
    _ = check
    r.record("compiled", true)
}
