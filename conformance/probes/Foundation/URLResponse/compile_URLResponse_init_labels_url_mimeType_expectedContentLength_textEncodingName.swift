// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_init_labels_url_mimeType_expectedContentLength_textEncodingName(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URL, String?, Int, String?) -> URLResponse = URLResponse.init(url:mimeType:expectedContentLength:textEncodingName:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
