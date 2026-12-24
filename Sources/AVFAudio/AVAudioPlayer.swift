// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/AVFAudio/AVAudioPlayer.md.
import Foundation
internal import NashiRuntime

@MainActor
@objc(AVAudioPlayerDelegate)
public protocol AVAudioPlayerDelegate: NSObjectProtocol {
    @objc optional func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool)
    @objc optional func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?)
    @available(iOS, introduced: 2.2, deprecated: 8.0)
    @objc optional func audioPlayerBeginInterruption(_ player: AVAudioPlayer)
    @available(iOS, introduced: 2.2, deprecated: 6.0)
    @objc optional func audioPlayerEndInterruption(_ player: AVAudioPlayer)
    @available(iOS, introduced: 6.0, deprecated: 8.0)
    @objc optional func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int)
    @available(iOS, introduced: 4.0, deprecated: 6.0)
    @objc optional func audioPlayerEndInterruption(_ player: AVAudioPlayer, withFlags flags: Int)
}

@objc(AVAudioPlayer)
open class AVAudioPlayer: NSObject, @unchecked Sendable {
    public init(contentsOf url: URL) throws {
        nashiUnimplemented("AVAudioPlayer.init(contentsOf:)")
    }
    public init(contentsOf url: URL, fileTypeHint utiString: String?) throws {
        nashiUnimplemented("AVAudioPlayer.init(contentsOf:fileTypeHint:)")
    }
    public init(data: Data) throws {
        nashiUnimplemented("AVAudioPlayer.init(data:)")
    }
    public init(data: Data, fileTypeHint utiString: String?) throws {
        nashiUnimplemented("AVAudioPlayer.init(data:fileTypeHint:)")
    }
    public init(contentsOfURL url: URL) throws {
        nashiUnimplemented("AVAudioPlayer.init(contentsOfURL:)")
    }
    public init(contentsOfURL url: URL, fileTypeHint utiString: String?) throws {
        nashiUnimplemented("AVAudioPlayer.init(contentsOfURL:fileTypeHint:)")
    }

    open func prepareToPlay() -> Bool {
        nashiUnimplemented("AVAudioPlayer.prepareToPlay()")
    }
    open func play() -> Bool {
        nashiUnimplemented("AVAudioPlayer.play()")
    }
    open func play(atTime time: TimeInterval) -> Bool {
        nashiUnimplemented("AVAudioPlayer.play(atTime:)")
    }
    open func pause() {
        nashiUnimplemented("AVAudioPlayer.pause()")
    }
    open func stop() {
        nashiUnimplemented("AVAudioPlayer.stop()")
    }
    open var isPlaying: Bool {
        nashiUnimplemented("AVAudioPlayer.isPlaying")
    }

    open var volume: Float {
        get { nashiUnimplemented("AVAudioPlayer.volume") }
        set { nashiUnimplemented("AVAudioPlayer.volume") }
    }
    open func setVolume(_ volume: Float, fadeDuration duration: TimeInterval) {
        nashiUnimplemented("AVAudioPlayer.setVolume(_:fadeDuration:)")
    }
    open var pan: Float {
        get { nashiUnimplemented("AVAudioPlayer.pan") }
        set { nashiUnimplemented("AVAudioPlayer.pan") }
    }
    open var enableRate: Bool {
        get { nashiUnimplemented("AVAudioPlayer.enableRate") }
        set { nashiUnimplemented("AVAudioPlayer.enableRate") }
    }
    open var rate: Float {
        get { nashiUnimplemented("AVAudioPlayer.rate") }
        set { nashiUnimplemented("AVAudioPlayer.rate") }
    }
    open var numberOfLoops: Int {
        get { nashiUnimplemented("AVAudioPlayer.numberOfLoops") }
        set { nashiUnimplemented("AVAudioPlayer.numberOfLoops") }
    }
    open var currentTime: TimeInterval {
        get { nashiUnimplemented("AVAudioPlayer.currentTime") }
        set { nashiUnimplemented("AVAudioPlayer.currentTime") }
    }
    open var duration: TimeInterval {
        nashiUnimplemented("AVAudioPlayer.duration")
    }
    open var deviceCurrentTime: TimeInterval {
        nashiUnimplemented("AVAudioPlayer.deviceCurrentTime")
    }
    open var numberOfChannels: Int {
        nashiUnimplemented("AVAudioPlayer.numberOfChannels")
    }

    open var isMeteringEnabled: Bool {
        get { nashiUnimplemented("AVAudioPlayer.isMeteringEnabled") }
        set { nashiUnimplemented("AVAudioPlayer.isMeteringEnabled") }
    }
    open func updateMeters() {
        nashiUnimplemented("AVAudioPlayer.updateMeters()")
    }
    open func averagePower(forChannel channelNumber: Int) -> Float {
        nashiUnimplemented("AVAudioPlayer.averagePower(forChannel:)")
    }
    open func peakPower(forChannel channelNumber: Int) -> Float {
        nashiUnimplemented("AVAudioPlayer.peakPower(forChannel:)")
    }

    open var delegate: (any AVAudioPlayerDelegate)? {
        get { nashiUnimplemented("AVAudioPlayer.delegate") }
        set { nashiUnimplemented("AVAudioPlayer.delegate") }
    }
    open var url: URL? {
        nashiUnimplemented("AVAudioPlayer.url")
    }
    open var data: Data? {
        nashiUnimplemented("AVAudioPlayer.data")
    }
    open var format: AVAudioFormat {
        nashiUnimplemented("AVAudioPlayer.format")
    }
    open var settings: [String: Any] {
        nashiUnimplemented("AVAudioPlayer.settings")
    }
}
