// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderWriting_itemProviderVisibilityForRepresentation_withTypeIdentifier(_ r: Recorder) {
    let check = { (type: any NSItemProviderWriting.Type) in
        let _: NSItemProviderRepresentationVisibility? = type.itemProviderVisibilityForRepresentation?(withTypeIdentifier: "public.text")
    }
    _ = check
    r.record("compiled", true)
}
