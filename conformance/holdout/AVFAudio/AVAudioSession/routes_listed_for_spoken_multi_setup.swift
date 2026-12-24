// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_routes_listed_for_spoken_multi_setup(_ r: Recorder) {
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
    func port(_ p: AVAudioSessionPortDescription) -> [String: Any] {
        ["type": p.portType.rawValue, "name": p.portName, "uid": p.uid,
         "channels": (p.channels.map { list in
             list.map { c -> [String: Any] in
                 ["name": c.channelName, "number": c.channelNumber, "label": Int(c.channelLabel), "port": c.owningPortUID]
             }
         }) as Any,
         "dataSources": (p.dataSources.map { $0.map { $0.dataSourceName } }) as Any,
         "selectedDataSource": (p.selectedDataSource.map { $0.dataSourceName }) as Any,
         "preferredDataSource": (p.preferredDataSource.map { $0.dataSourceName }) as Any,
         "voiceProcessing": p.hasHardwareVoiceCallProcessing,
         "spatial": p.isSpatialAudioEnabled,
         "bluetoothMicrophone": p.bluetoothMicrophoneExtension != nil]
    }
    func route() -> [String: Any] {
        let r = s.currentRoute
        return ["inputs": r.inputs.map(port), "outputs": r.outputs.map(port)]
    }
    try? s.setCategory(.multiRoute, mode: .default, options: [])
    r.record("activate", attempt { try s.setActive(true) })
    r.record("route", route())
    r.record("available", (s.availableInputs.map { $0.map(port) }) as Any)
    try? s.setActive(false)
    try? s.setCategory(.playAndRecord, mode: .videoRecording, options: [])
    r.record("video_route", route())
}
