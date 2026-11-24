// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_user_password(_ r: Recorder) {
    r.record("user", "na:me@x".addingPercentEncoding(withAllowedCharacters: .urlUserAllowed))
    r.record("password", "p@ss:w/rd".addingPercentEncoding(withAllowedCharacters: .urlPasswordAllowed))
}
