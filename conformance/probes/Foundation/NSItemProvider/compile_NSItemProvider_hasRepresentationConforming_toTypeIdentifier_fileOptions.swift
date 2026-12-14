// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProvider_hasRepresentationConforming_toTypeIdentifier_fileOptions(_ r: Recorder) {
    let check = { (p: NSItemProvider) in
        let _: (String, NSItemProviderFileOptions) -> Bool = p.hasRepresentationConforming
    }
    _ = check
    r.record("compiled", true)
}
