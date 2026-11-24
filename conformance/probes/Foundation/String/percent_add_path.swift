// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_percent_add_path(_ r: Recorder) {
    r.record("value", "/dir name/file?x#y;z".addingPercentEncoding(withAllowedCharacters: .urlPathAllowed))
}
