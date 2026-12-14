// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u21_bridge_wrong_or_unknown_url_link(_ r: Recorder) {
    let object = NSAttributedString(
        string: "abc",
        attributes: [
            NSAttributedString.Key("NSLink"): URL(string: "https://example.test/url")!
        ])
    let implicitScope = AttributedString(object)
    r.record("implicitLink", implicitScope.link?.absoluteString)
    do {
        let scoped = try AttributedString(object, including: \.foundation)
        r.record("scopedLink", scoped.link?.absoluteString)
        r.record("threw", false)
    } catch {
        let failure = error as NSError
        r.record("threw", true)
        r.record("domain", failure.domain)
        r.record("code", failure.code)
    }
}
