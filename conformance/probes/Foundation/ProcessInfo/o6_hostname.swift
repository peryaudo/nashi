// SPDX-License-Identifier: Apache-2.0
// O6: hostName is non-empty; how it relates to gethostname (equal, prefix, suffix, case).
import Foundation
import ProbeKit

func probe_Foundation_ProcessInfo_o6_hostname(_ r: Recorder) {
    var buf = [CChar](repeating: 0, count: 256)
    gethostname(&buf, 255)
    let h = String(cString: buf)
    let n = ProcessInfo.processInfo.hostName
    r.record("nonempty", !n.isEmpty)
    r.record("equals_gethostname", n == h)
    r.record("equals_ignoring_case", n.lowercased() == h.lowercased())
    r.record("has_prefix_gethostname", n.hasPrefix(h))
    r.record("gethostname_has_prefix_name", h.hasPrefix(n))
    r.record("name_ends_local", n.hasSuffix(".local"))
    r.record("gethostname_ends_local", h.hasSuffix(".local"))
    r.record("name_has_dot", n.contains("."))
    r.record("same_on_second_read", n == ProcessInfo.processInfo.hostName)
}
