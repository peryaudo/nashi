// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_reader_string_factory(_ r: Recorder) {
    let bytes = Data("salut".utf8)
    for type in ["public.utf8-plain-text", "public.plain-text", "public.utf16-plain-text", "com.example.x"] {
        do {
            let string = try NSString.object(withItemProviderData: bytes, typeIdentifier: type)
            r.record(type, [string as String])
        } catch {
            let error = error as NSError
            r.record(type, [error.domain, String(error.code)])
        }
    }
}
