// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_compile_HTTPURLResponse_alternate_initializer(_ r: Recorder) {
    func checkDeclaration() {
        let _: (URL, Int, String?, [String: String]?) -> HTTPURLResponse? = HTTPURLResponse.init(URL:statusCode:HTTPVersion:headerFields:)
    }
    _ = checkDeclaration
    r.record("compiled", true)
}
