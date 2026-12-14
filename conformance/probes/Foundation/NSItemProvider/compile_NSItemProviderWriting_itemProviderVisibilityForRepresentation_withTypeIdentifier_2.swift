// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_compile_NSItemProviderWriting_itemProviderVisibilityForRepresentation_withTypeIdentifier_2(_ r: Recorder) {
    let check = { (object: any NSItemProviderWriting) in
        let _: NSItemProviderRepresentationVisibility? = object.itemProviderVisibilityForRepresentation?(withTypeIdentifier: "public.text")
    }
    _ = check
    r.record("compiled", true)
}
