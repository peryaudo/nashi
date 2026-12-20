// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import ProbeKit


@MainActor
func probe_SwiftData_Store_version_components(_ r: Recorder) {
    let versions = [Schema.Version(1, 0, 0), Schema.Version(0, 0, 0), Schema.Version(1, 2, 3), Schema.Version(10, 20, 30)]
    r.record("descriptions", versions.map { $0.description })
    r.record("components", versions.map { [$0.major, $0.minor, $0.patch] })
    r.record("less", [Schema.Version(1, 9, 9) < Schema.Version(2, 0, 0),
                      Schema.Version(1, 2, 0) < Schema.Version(1, 10, 0),
                      Schema.Version(1, 0, 1) < Schema.Version(1, 0, 2),
                      versions[0] < versions[0]])
}
