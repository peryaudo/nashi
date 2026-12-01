// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_p3_separators_other(_ r: Recorder) {
    func ns(_ s: String) -> NSString { NSString(string: s) }
    let texts = ["///", "/usr///lib", "x///y//", "/usr/", "xy//", "a//b//c"]
    r.record("pathComponents", texts.map { ns($0).pathComponents })
    r.record("lastPathComponent", texts.map { ns($0).lastPathComponent })
    r.record("deletingLastPathComponent", texts.map { ns($0).deletingLastPathComponent })
}
