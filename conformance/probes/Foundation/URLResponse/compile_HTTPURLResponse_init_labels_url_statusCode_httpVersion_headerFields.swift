// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_init_labels_url_statusCode_httpVersion_headerFields(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URL, Int, String?, [String: String]?) -> HTTPURLResponse? = HTTPURLResponse.init(url:statusCode:httpVersion:headerFields:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
