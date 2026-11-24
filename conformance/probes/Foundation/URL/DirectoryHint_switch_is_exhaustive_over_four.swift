// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_DirectoryHint_switch_is_exhaustive_over_four(_ r: Recorder) {
    func name(_ h: URL.DirectoryHint) -> String {
        switch h {
        case .isDirectory: return "isDirectory"
        case .notDirectory: return "notDirectory"
        case .checkFileSystem: return "checkFileSystem"
        case .inferFromPath: return "inferFromPath"
        @unknown default: return "unknown"
        }
    }
    r.record("names", [name(.isDirectory), name(.notDirectory), name(.checkFileSystem), name(.inferFromPath)])
}
