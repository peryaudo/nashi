// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p6_isAbsolutePath(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["/", "/a", "a", "a/b", "", "~", "~/a", "~user/a", "./a", "//a", " /a"]
    r.record("texts", texts)
    r.record("isAbsolutePath", texts.map { ns($0).isAbsolutePath })
}
