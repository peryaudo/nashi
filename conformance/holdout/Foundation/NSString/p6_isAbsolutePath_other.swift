// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p6_isAbsolutePath_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["/x/y/", "x/", "~x", "~/", "../a", "\t/a", "///", "a~/b"]
    r.record("texts", texts)
    r.record("isAbsolutePath", texts.map { ns($0).isAbsolutePath })
}
