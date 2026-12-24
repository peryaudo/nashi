// SPDX-License-Identifier: Apache-2.0
import Foundation
import Network
import WiFiAware
import ProbeKit

@MainActor
func probe_Network_PathMonitor_compile_path_wifi_aware(_ r: Recorder) {
    if #available(iOS 26.0, *) {
        let _: (NWPath) async throws -> Void = { _ = try await $0.wifiAware }
    }
    r.record("compiles", true)
}
