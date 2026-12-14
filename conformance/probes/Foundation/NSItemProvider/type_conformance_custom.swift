// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_type_conformance_custom(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "com.example.custom", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    let types = ["com.example.custom", "public.data", "public.item", "public.content", "", "COM.EXAMPLE.CUSTOM"]
    r.record("conforms", types.map { p.hasItemConformingToTypeIdentifier($0) })
}
