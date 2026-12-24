// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_ports(_ r: Recorder) {
    let _: (String) -> AVAudioSession.Port = AVAudioSession.Port.init(rawValue:)
    let _: KeyPath<AVAudioSession.Port, String> = \AVAudioSession.Port.rawValue
    let _: AVAudioSession.Port = AVAudioSession.Port.airPlay
    let _: AVAudioSession.Port = AVAudioSession.Port.AVB
    let _: AVAudioSession.Port = AVAudioSession.Port.bluetoothA2DP
    let _: AVAudioSession.Port = AVAudioSession.Port.bluetoothHFP
    let _: AVAudioSession.Port = AVAudioSession.Port.bluetoothLE
    let _: AVAudioSession.Port = AVAudioSession.Port.builtInMic
    let _: AVAudioSession.Port = AVAudioSession.Port.builtInReceiver
    let _: AVAudioSession.Port = AVAudioSession.Port.builtInSpeaker
    let _: AVAudioSession.Port = AVAudioSession.Port.carAudio
    let _: AVAudioSession.Port = AVAudioSession.Port.continuityMicrophone
    let _: AVAudioSession.Port = AVAudioSession.Port.displayPort
    let _: AVAudioSession.Port = AVAudioSession.Port.fireWire
    let _: AVAudioSession.Port = AVAudioSession.Port.HDMI
    let _: AVAudioSession.Port = AVAudioSession.Port.headphones
    let _: AVAudioSession.Port = AVAudioSession.Port.headsetMic
    let _: AVAudioSession.Port = AVAudioSession.Port.lineIn
    let _: AVAudioSession.Port = AVAudioSession.Port.lineOut
    let _: AVAudioSession.Port = AVAudioSession.Port.PCI
    let _: AVAudioSession.Port = AVAudioSession.Port.thunderbolt
    let _: AVAudioSession.Port = AVAudioSession.Port.usbAudio
    let _: AVAudioSession.Port = AVAudioSession.Port.virtual
    let _: (Int) -> AVAudioSession.StereoOrientation? = AVAudioSession.StereoOrientation.init(rawValue:)
    let _: KeyPath<AVAudioSession.StereoOrientation, Int> = \AVAudioSession.StereoOrientation.rawValue
    let _: AVAudioSession.StereoOrientation = AVAudioSession.StereoOrientation.landscapeLeft
    let _: AVAudioSession.StereoOrientation = AVAudioSession.StereoOrientation.landscapeRight
    let _: AVAudioSession.StereoOrientation = AVAudioSession.StereoOrientation.none
    let _: AVAudioSession.StereoOrientation = AVAudioSession.StereoOrientation.portrait
    let _: AVAudioSession.StereoOrientation = AVAudioSession.StereoOrientation.portraitUpsideDown
    func port(_ p: AVAudioSessionPortDescription) throws {
        let _: AVAudioSessionPortExtensionBluetoothMicrophone? = p.bluetoothMicrophoneExtension
        let _: [AVAudioSessionChannelDescription]? = p.channels
        let _: [AVAudioSessionDataSourceDescription]? = p.dataSources
        let _: Bool = p.hasHardwareVoiceCallProcessing
        let _: Bool = p.isSpatialAudioEnabled
        let _: String = p.portName
        let _: AVAudioSession.Port = p.portType
        let _: AVAudioSessionDataSourceDescription? = p.preferredDataSource
        let _: AVAudioSessionDataSourceDescription? = p.selectedDataSource
        let _: String = p.uid
        try p.setPreferredDataSource(nil)
    }
    func microphone(_ e: AVAudioSessionPortExtensionBluetoothMicrophone) {
        let _: AVAudioSessionCapability = e.farFieldCapture
        let _: AVAudioSessionCapability = e.highQualityRecording
    }
    r.record("compiles", true)
}
