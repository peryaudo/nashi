// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_replacing_regex_template(_ r: Recorder) {
    r.record("value", "key=value".replacingOccurrences(of: "([a-z]+)=([a-z]+)", with: "$2<-$1", options: .regularExpression))
    r.record("wholeMatch", "abc".replacingOccurrences(of: "b", with: "[$0]", options: .regularExpression))
}
