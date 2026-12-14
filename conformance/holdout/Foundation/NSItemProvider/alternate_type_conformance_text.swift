// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_type_conformance_text(_ r: Recorder) {
    let p = NSItemProvider()
    p.registerDataRepresentation(forTypeIdentifier: "public.plain-text", visibility: .all) { done in
        done(Data([1]), nil)
        return nil
    }
    let types = ["public.utf8-plain-text", "public.plain-text", "public.text", "public.data", "public.item", "public.content", "public.url", "PUBLIC.UTF8-PLAIN-TEXT", ""]
    r.record("conforms", types.map { p.hasItemConformingToTypeIdentifier($0) })
}
