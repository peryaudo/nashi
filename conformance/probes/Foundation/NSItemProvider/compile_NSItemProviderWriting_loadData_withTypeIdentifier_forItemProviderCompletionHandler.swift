// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderWriting_loadData_withTypeIdentifier_forItemProviderCompletionHandler(_ r: Recorder) {
    let check = { (object: any NSItemProviderWriting) in
        let _: Progress? = object.loadData(withTypeIdentifier: "public.text", forItemProviderCompletionHandler: { _, _ in })
    }
    _ = check
    r.record("compiled", true)
}
