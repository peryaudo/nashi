// SPDX-License-Identifier: Apache-2.0

// Where a player is, as a function of the session's clock (docs/spec/AVFAudio/AVAudioPlayer.md,
// "Playback"). Every change starts from `advance(to:)`.
internal import NashiRuntime

struct Playback {
    let duration: Double
    private(set) var isPlaying = false
    /// The position in seconds at the clock reading `anchor`, which lies ahead while a start waits.
    private var position = 0.0
    private var anchor = 0.0
    private var completedPasses = 0
    /// How many places playback has started from: a new one after a start or a seek, so that a
    /// device goes on where it is through every other change.
    private(set) var starts: UInt64 = 0
    /// Set by a seek to the end while playing: playback goes back to the start at the next turn.
    private(set) var isWrapPending = false
    /// Natural ends that no delegate has been told of.
    var unreportedEnds = 0
    /// Playback ran to its end, and nothing has started or moved it since.
    private(set) var hasReachedEnd = false
    /// `enableRate` as it was when the player was prepared; nil while it is not prepared.
    private var preparedRate: Bool?
    private(set) var rate: Float = 1
    var enableRate = false
    private(set) var numberOfLoops = 0

    init(duration: Double) {
        self.duration = duration
    }

    var currentTime: Double { position }

    var speed: Double {
        guard preparedRate == true else { return 1 }
        guard rate.isFinite else { nashiUnimplemented("AVAudioPlayer.rate that is not finite") }
        return Double(max(rate, 0))
    }

    /// Seconds of silence before a delayed start.
    func delay(at now: Double) -> Double { max(0, anchor - now) }

    /// The pass being played, from 0.
    var pass: Int { completedPasses }

    /// The pass after which playback ends, or -1 without end.
    var lastPass: Int {
        numberOfLoops < 0 ? -1 : max(numberOfLoops, 1) - 1
    }

    private var passesLeft: Int { max(0, lastPass - completedPasses) }

    /// The clock reading at which the timer has something to do.
    var nextEvent: Double? {
        if unreportedEnds > 0 || isWrapPending { return 0 }
        guard isPlaying, numberOfLoops >= 0 else { return nil }
        return anchor + max(0, duration - position) / speed
    }

    mutating func advance(to now: Double) {
        guard isPlaying, !isWrapPending, now >= anchor else { return }
        var next = position + (now - anchor) * speed
        anchor = now
        if next >= duration {
            if numberOfLoops < 0 {
                next = duration > 0 ? next.truncatingRemainder(dividingBy: duration) : 0
            } else {
                // Counted at once: a short sound may have looped very often since the last reading.
                let ended = duration > 0 ? (next / duration).rounded(.down) : .infinity
                guard ended <= Double(passesLeft) else {
                    finish()
                    return
                }
                completedPasses += Int(ended)
                next -= ended * duration
            }
        }
        position = next
    }

    private mutating func finish() {
        isPlaying = false
        position = 0
        completedPasses = 0
        preparedRate = nil
        unreportedEnds += 1
        hasReachedEnd = true
    }

    mutating func wrap(at now: Double) {
        guard isWrapPending else { return }
        isWrapPending = false
        position = 0
        anchor = max(anchor, now)
        starts += 1
    }

    mutating func prepare() {
        if preparedRate == nil { preparedRate = enableRate }
    }

    mutating func play(at now: Double) {
        prepare()
        guard !isPlaying else { return }
        anchor = now
        isPlaying = true
        hasReachedEnd = false
        starts += 1
    }

    /// Starts when the clock reads `time`; a player that plays or waits goes on as it was.
    mutating func play(atClock time: Double, now: Double) {
        prepare()
        guard !isPlaying, time > now else { return }
        isPlaying = true
        hasReachedEnd = false
        anchor = time
        starts += 1
    }

    mutating func pause() {
        isPlaying = false
        isWrapPending = false
    }

    mutating func stop() {
        pause()
        preparedRate = nil
        completedPasses = 0
    }

    mutating func seek(to time: Double) {
        position = min(max(time, 0), duration)
        hasReachedEnd = false
        starts += 1
        isWrapPending = isPlaying && duration > 0 && position >= duration
    }

    mutating func setRate(_ value: Float) { rate = value }
    mutating func setNumberOfLoops(_ value: Int) { numberOfLoops = value }
}
