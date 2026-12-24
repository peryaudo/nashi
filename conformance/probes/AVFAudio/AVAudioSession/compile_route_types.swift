// SPDX-License-Identifier: Apache-2.0
import AVFAudio
import Foundation
import ProbeKit

@MainActor
func probe_AVFAudio_AVAudioSession_compile_route_types(_ r: Recorder) {
    let _: (String) -> AVAudioSession.Location = AVAudioSession.Location.init(rawValue:)
    let _: KeyPath<AVAudioSession.Location, String> = \AVAudioSession.Location.rawValue
    let _: AVAudioSession.Location = AVAudioSession.Location.lower
    let _: AVAudioSession.Location = AVAudioSession.Location.upper
    let _: (String) -> AVAudioSession.Orientation = AVAudioSession.Orientation.init(rawValue:)
    let _: KeyPath<AVAudioSession.Orientation, String> = \AVAudioSession.Orientation.rawValue
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.back
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.bottom
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.front
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.left
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.right
    let _: AVAudioSession.Orientation = AVAudioSession.Orientation.top
    let _: (String) -> AVAudioSession.PolarPattern = AVAudioSession.PolarPattern.init(rawValue:)
    let _: KeyPath<AVAudioSession.PolarPattern, String> = \AVAudioSession.PolarPattern.rawValue
    let _: AVAudioSession.PolarPattern = AVAudioSession.PolarPattern.cardioid
    let _: AVAudioSession.PolarPattern = AVAudioSession.PolarPattern.omnidirectional
    let _: AVAudioSession.PolarPattern = AVAudioSession.PolarPattern.stereo
    let _: AVAudioSession.PolarPattern = AVAudioSession.PolarPattern.subcardioid
    let _: AudioChannelLabel = UInt32(0)
    func route(_ d: AVAudioSessionRouteDescription) {
        let _: [AVAudioSessionPortDescription] = d.inputs
        let _: [AVAudioSessionPortDescription] = d.outputs
    }
    func capability(_ c: AVAudioSessionCapability) {
        let _: Bool = c.isEnabled
        let _: Bool = c.isSupported
    }
    func channel(_ c: AVAudioSessionChannelDescription) {
        let _: AudioChannelLabel = c.channelLabel
        let _: String = c.channelName
        let _: Int = c.channelNumber
        let _: String = c.owningPortUID
    }
    func source(_ d: AVAudioSessionDataSourceDescription) throws {
        let _: NSNumber = d.dataSourceID
        let _: String = d.dataSourceName
        let _: AVAudioSession.Location? = d.location
        let _: AVAudioSession.Orientation? = d.orientation
        let _: AVAudioSession.PolarPattern? = d.preferredPolarPattern
        let _: AVAudioSession.PolarPattern? = d.selectedPolarPattern
        let _: [AVAudioSession.PolarPattern]? = d.supportedPolarPatterns
        try d.setPreferredPolarPattern(AVAudioSession.PolarPattern.cardioid)
        try d.setPreferredPolarPattern(nil)
    }
    r.record("compiles", true)
}
