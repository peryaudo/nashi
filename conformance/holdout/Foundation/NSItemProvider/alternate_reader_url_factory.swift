// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSItemProvider_alternate_reader_url_factory(_ r: Recorder) {
    let bytes = Data("https://example.com/b".utf8)
    for type in ["public.url", "public.plain-text"] {
        do {
            let url = try NSURL.object(withItemProviderData: bytes, typeIdentifier: type)
            r.record(type, [url.absoluteString])
        } catch {
            let error = error as NSError
            r.record(type, [error.domain, String(error.code)])
        }
    }
}
