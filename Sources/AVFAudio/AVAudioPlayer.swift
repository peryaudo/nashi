// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/AVFAudio/AVAudioPlayer.md.
import Foundation
internal import CNashiAudio
internal import NashiRuntime

@MainActor
@objc(AVAudioPlayerDelegate)
public protocol AVAudioPlayerDelegate: NSObjectProtocol {
    @objc optional func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool)
    @objc optional func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: (any Error)?)
    @available(iOS, introduced: 2.2, deprecated: 8.0)
    @objc optional func audioPlayerBeginInterruption(_ player: AVAudioPlayer)
    @available(iOS, introduced: 6.0, deprecated: 8.0)
    @objc optional func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int)
}

/// The player as the run-loop timer holds it: weakly, so that a released player falls silent.
private final class WeakPlayer: @unchecked Sendable {
    weak var player: AVAudioPlayer?
    init(_ player: AVAudioPlayer) { self.player = player }
}

@objc(AVAudioPlayer)
open class AVAudioPlayer: NSObject {
    private let sound: AudioSound
    private let sourceURL: URL?
    private let sourceData: Data?
    // Guards everything below; no callout is made with it held.
    private let lock = NSRecursiveLock()
    private var playback: Playback
    private var storedVolume: Float = 1
    private var storedPan: Float = 0
    /// The audible volume moving from `from` to `storedVolume`.
    private var fade: (from: Float, start: Double, duration: Double)?
    private var metering = false
    private var meters: (average: [Float], peak: [Float]) = ([], [])
    private var timer: Timer?
    private weak var storedDelegate: (any AVAudioPlayerDelegate)?
    // Guards the two below. `made` holds every living player, for `nashi audio`.
    private static let keys = NSLock()
    nonisolated(unsafe) private static var lastKey: UInt64 = 0
    nonisolated(unsafe) private static var made: [WeakPlayer] = []
    private let key: UInt64

    private init(sound: AudioSound, url: URL?, data: Data?) {
        self.sound = sound
        sourceURL = url
        sourceData = data
        playback = Playback(duration: sound.duration)
        key = Self.keys.withLock {
            Self.lastKey += 1
            return Self.lastKey
        }
        super.init()
        Self.keys.withLock {
            Self.made.removeAll { $0.player == nil }
            Self.made.append(WeakPlayer(self))
        }
    }

    public convenience init(contentsOf url: URL) throws {
        try self.init(contentsOf: url, fileTypeHint: nil)
    }
    public convenience init(contentsOf url: URL, fileTypeHint utiString: String?) throws {
        let sound = try AudioSound(data: AudioSound.contents(of: url), hint: utiString, pathExtension: url.pathExtension)
        self.init(sound: sound, url: url, data: nil)
    }
    public convenience init(data: Data) throws {
        try self.init(data: data, fileTypeHint: nil)
    }
    public convenience init(data: Data, fileTypeHint utiString: String?) throws {
        self.init(sound: try AudioSound(data: data, hint: utiString, pathExtension: ""), url: nil, data: data)
    }

    deinit {
        timer?.invalidate()
        AudioOutput.set(nil, for: key)
    }

    /// The players the app still holds, in the order of their making.
    static var living: [AVAudioPlayer] {
        keys.withLock { made.compactMap(\.player) }.sorted { $0.key < $1.key }
    }

    /// What the public getters would answer now, worked out on a copy, so that reading changes nothing.
    var reported: AudioReport.Player {
        lock.lock()
        defer { lock.unlock() }
        var now = playback
        now.advance(to: Self.clock)
        return AudioReport.Player(file: sourceURL?.lastPathComponent, data: sourceURL == nil ? true : nil,
                                  isPlaying: now.isPlaying, currentTime: now.currentTime, duration: sound.duration,
                                  volume: storedVolume, numberOfLoops: now.numberOfLoops, reachedEnd: now.hasReachedEnd)
    }

    /// The session's clock, which `Date` reads.
    private static var clock: Double { Date().timeIntervalSinceReferenceDate }

    private func read<T>(_ body: (Double) -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        let now = Self.clock
        playback.advance(to: now)
        return body(now)
    }

    /// A change of what is heard: the timer and the device follow it.
    private func change<T>(_ body: (Double) -> T) -> T {
        read { now in
            let result = body(now)
            schedule(now)
            sendToDevice(now)
            return result
        }
    }

    private func schedule(_ now: Double) {
        timer?.invalidate()
        timer = nil
        guard let due = playback.nextEvent, due.isFinite else { return }
        let box = WeakPlayer(self)
        let next = Timer(timeInterval: max(0, due - now), repeats: false) { _ in box.player?.timerFired() }
        RunLoop.main.add(next, forMode: .default)
        timer = next
    }

    private func timerFired() {
        let ends = change { now in
            playback.wrap(at: now)
            defer { playback.unreportedEnds = 0 }
            return playback.unreportedEnds
        }
        let box = WeakPlayer(self)
        for _ in 0..<ends {
            MainActor.assumeIsolated {
                if let player = box.player {
                    player.delegate?.audioPlayerDidFinishPlaying?(player, successfully: true)
                }
            }
        }
    }

    private func audibleVolume(_ now: Double) -> Float {
        guard let fade, now < fade.start + fade.duration else { return storedVolume }
        return fade.from + (storedVolume - fade.from) * Float((now - fade.start) / fade.duration)
    }

    /// Puts the player on the device while it plays. A natural end leaves it there to finish, which
    /// the device does a little before or after the clock; `pause` and `stop` take it off.
    private func sendToDevice(_ now: Double) {
        guard AudioOutput.isWanted, playback.isPlaying, let clip = sound.clip, let layout = sound.layout else { return }
        guard !playback.isWrapPending else {
            AudioOutput.set(nil, for: key)
            return
        }
        if layout.channels > 2 { nashiUnimplemented("AVAudioPlayer: more than two channels on a sound device") }
        var voice = NashiAudioVoice()
        voice.clip = clip.raw
        voice.speed = playback.speed
        voice.position = playback.currentTime * layout.sampleRate
        voice.delay = playback.delay(at: now)
        voice.start = playback.starts
        voice.pass = Int64(playback.pass)
        voice.last_pass = Int64(playback.lastPass)
        voice.volume = audibleVolume(now)
        voice.target_volume = storedVolume
        voice.fade = fade.map { max(0, $0.start + $0.duration - now) } ?? 0
        voice.pan = storedPan
        AudioOutput.set(voice, for: key)
    }

    /// The layout the player plays; nil if its header was cut short.
    private func playable(_ member: String) -> AudioLayout? {
        if sound.layout?.sampleRate == 0 { nashiUnimplemented("AVAudioPlayer.\(member) of samples at a rate of 0") }
        return sound.layout
    }

    open func prepareToPlay() -> Bool {
        guard playable("prepareToPlay()") != nil else { return false }
        return change { _ in
            AVAudioSession.sharedInstance().activateForPlayback()
            playback.prepare()
            return true
        }
    }
    open func play() -> Bool {
        guard playable("play()") != nil else { return false }
        return change { now in
            AVAudioSession.sharedInstance().activateForPlayback()
            playback.play(at: now)
            return true
        }
    }
    open func play(atTime time: TimeInterval) -> Bool {
        guard playable("play(atTime:)") != nil else {
            nashiUnimplemented("AVAudioPlayer.play(atTime:) of a sound without a format")
        }
        return change { now in
            AVAudioSession.sharedInstance().activateForPlayback()
            playback.play(atClock: time, now: now)
            return true
        }
    }
    open func pause() {
        change { _ in
            playback.pause()
            fade = nil
            AudioOutput.set(nil, for: key)
        }
    }
    open func stop() {
        change { _ in
            playback.stop()
            fade = nil
            AudioOutput.set(nil, for: key)
        }
    }
    open var isPlaying: Bool {
        read { _ in playback.isPlaying }
    }

    open var volume: Float {
        get { read { _ in storedVolume } }
        set {
            change { _ in
                storedVolume = newValue
                fade = nil
            }
        }
    }
    open func setVolume(_ volume: Float, fadeDuration duration: TimeInterval) {
        change { now in
            let from = audibleVolume(now)
            fade = playback.isPlaying && duration > 0 ? (from, now, duration) : nil
            storedVolume = volume
        }
    }
    open var pan: Float {
        get { read { _ in storedPan } }
        set { change { _ in storedPan = newValue } }
    }
    open var enableRate: Bool {
        get { read { _ in playback.enableRate } }
        set { change { _ in playback.enableRate = newValue } }
    }
    open var rate: Float {
        get { read { _ in playback.rate } }
        set { change { _ in playback.setRate(newValue) } }
    }
    open var numberOfLoops: Int {
        get { read { _ in playback.numberOfLoops } }
        set { change { _ in playback.setNumberOfLoops(newValue) } }
    }
    open var currentTime: TimeInterval {
        get { read { _ in playback.currentTime } }
        set {
            if newValue.isNaN { nashiUnimplemented("AVAudioPlayer.currentTime set to NaN") }
            change { now in playback.seek(to: newValue) }
        }
    }
    open var duration: TimeInterval {
        sound.duration
    }
    open var deviceCurrentTime: TimeInterval {
        Self.clock
    }
    open var numberOfChannels: Int {
        sound.layout?.channels ?? 0
    }

    open var isMeteringEnabled: Bool {
        get { read { _ in metering } }
        set {
            read { _ in
                metering = newValue
                meters = ([], [])
            }
        }
    }
    open func updateMeters() {
        read { _ in
            guard metering, playback.isPlaying, let clip = sound.clip, let layout = sound.layout else {
                meters = ([], [])
                return
            }
            let end = min(Int(playback.currentTime * layout.sampleRate), sound.frames)
            // Both are largest magnitudes of the samples as the file holds them: the average over the
            // last fifth of a second, the peak held over the last second.
            func levels(over seconds: Double) -> [Float] {
                let start = max(0, end - Int(layout.sampleRate * seconds))
                return (0..<layout.channels).map { channel in
                    var top: Float = 0
                    for frame in start..<end {
                        let sample = clip.raw.samples[frame * layout.channels + channel]
                        if sample.isFinite { top = max(top, abs(sample)) }
                    }
                    return Self.decibels(top)
                }
            }
            meters = (levels(over: 0.2), levels(over: 1))
        }
    }
    /// Full scale is 0 dB; a playing meter reads no lower than -120.
    private static func decibels(_ level: Float) -> Float {
        min(0, max(-120, 20 * log10(level)))
    }
    private func meter(_ values: [Float], _ channel: Int) -> Float {
        values.indices.contains(channel) ? values[channel] : -160
    }
    open func averagePower(forChannel channelNumber: Int) -> Float {
        read { _ in meter(meters.average, channelNumber) }
    }
    open func peakPower(forChannel channelNumber: Int) -> Float {
        read { _ in meter(meters.peak, channelNumber) }
    }

    open var delegate: (any AVAudioPlayerDelegate)? {
        get { lock.withLock { storedDelegate } }
        set { lock.withLock { storedDelegate = newValue } }
    }
    open var url: URL? {
        sourceURL
    }
    open var data: Data? {
        sourceData
    }
    open var format: AVAudioFormat {
        guard let layout = playable("format")?.delivered ?? sound.cutHeader else {
            nashiUnimplemented("AVAudioPlayer.format of a header cut before its sample rate")
        }
        return AVAudioFormat(layout: layout)
    }
    open var settings: [String: Any] {
        var settings: [String: Any]
        if let layout = playable("settings") {
            settings = format.settings
            // The file's width, where the format has that of the delivered samples.
            if layout.encoding == .float { settings[AVLinearPCMBitDepthKey] = layout.bits }
        } else {
            settings = [AVFormatIDKey: 0, AVNumberOfChannelsKey: 0, AVSampleRateKey: 0.0]
        }
        settings["AVAudioFileTypeKey"] = sound.fileType
        settings["AVEncoderBitRateKey"] = 0
        return settings
    }
}
