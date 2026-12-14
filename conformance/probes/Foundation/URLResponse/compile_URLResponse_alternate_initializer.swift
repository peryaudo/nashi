// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_URLResponse_alternate_initializer(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URL, String?, Int, String?) -> URLResponse = URLResponse.init(URL:MIMEType:expectedContentLength:textEncodingName:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
