// SPDX-License-Identifier: Apache-2.0
// U11, U12: the route and lists before the app sets anything.
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_a_fresh_route(_ r: Recorder) {
    let s = AVAudioSession.sharedInstance()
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
    r.record("route", route())
    r.record("available_inputs", (s.availableInputs.map { $0.map(port) }) as Any)
    r.record("available_categories", s.availableCategories.map { $0.rawValue })
    r.record("available_modes", s.availableModes.map { $0.rawValue })
    r.record("input_sources", (s.inputDataSources.map { $0.map { $0.dataSourceName } }) as Any)
    r.record("output_sources", (s.outputDataSources.map { $0.map { $0.dataSourceName } }) as Any)
    r.record("input_source", (s.inputDataSource.map { $0.dataSourceName }) as Any)
    r.record("output_source", (s.outputDataSource.map { $0.dataSourceName }) as Any)
}
