// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_description_and_mirror(_ r: Recorder) {
    let ls: [(String, Locale)] = [("en_US", Locale(identifier: "en_US")), ("current", Locale.current), ("autoupdating", Locale.autoupdatingCurrent)]
    for (n, l) in ls {
        r.record(n + ".description", l.description)
        r.record(n + ".debugDescription", l.debugDescription)
        r.record(n + ".mirror", Mirror(reflecting: l).children.map { "\($0.label ?? "nil")=\($0.value)" })
    }
}
