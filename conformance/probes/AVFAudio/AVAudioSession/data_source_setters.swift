// SPDX-License-Identifier: Apache-2.0
// D22, U13.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_data_source_setters(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
    defer {
        try? s.setActive(false)
        try? s.setCategory(.soloAmbient, mode: .default, policy: .default, options: [])
    }
    func attempt(_ body: () throws -> Void) -> [String: Any] {
        do {
            try body()
            return ["ok": true]
        } catch {
            let e = error as NSError
            return ["ok": false, "domain": e.domain, "code": e.code, "userInfoKeys": e.userInfo.keys.sorted()]
        }
    }
    try? s.setCategory(.playAndRecord)
    r.record("activate", attempt { try s.setActive(true) })
    r.record("input_nil", attempt { try s.setInputDataSource(nil) })
    r.record("output_nil", attempt { try s.setOutputDataSource(nil) })
    r.record("output_port_nil", s.currentRoute.outputs.map { p in attempt { try p.setPreferredDataSource(nil) } })
    r.record("input_port_nil", s.currentRoute.inputs.map { p in attempt { try p.setPreferredDataSource(nil) } })
    if let source = s.inputDataSources?.first {
        r.record("first", ["name": source.dataSourceName, "id": source.dataSourceID.intValue,
                           "location": (source.location.map { $0.rawValue }) as Any,
                           "orientation": (source.orientation.map { $0.rawValue }) as Any,
                           "patterns": (source.supportedPolarPatterns.map { $0.map { $0.rawValue } }) as Any,
                           "selected": (source.selectedPolarPattern.map { $0.rawValue }) as Any,
                           "preferred": (source.preferredPolarPattern.map { $0.rawValue }) as Any])
        r.record("select", attempt { try s.setInputDataSource(source) })
        r.record("pattern_nil", attempt { try source.setPreferredPolarPattern(nil) })
    } else {
        r.record("first", "none")
    }
}
