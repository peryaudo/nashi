// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func maskedComponent(_ component: String) -> String {
    if component == NSUserName() || component == NSFullUserName() { return "<USER>" }
    return UUID(uuidString: component) == nil ? component : "<UUID>"
}

func probe_Foundation_SandboxDirectories_home_shape(_ r: Recorder) {
    let home = NSHomeDirectory()
    let components = home.split(separator: "/")
    r.record("suffix", components.suffix(4).map { maskedComponent(String($0)) })
    r.record("uuidCount", components.filter { UUID(uuidString: String($0)) != nil }.count)
    r.record("startsWithSlash", home.hasPrefix("/"))
    r.record("endsWithSlash", home.hasSuffix("/"))
}
