// SPDX-License-Identifier: Apache-2.0
import CNashiAudio
import Foundation
import XCTest

final class MiniaudioTests: XCTestCase {
    func testDecodesWAVFromMemoryAndRefusesOtherBytes() {
        // A 16-bit stereo WAV of two frames at 8000 Hz.
        let samples: [Int16] = [0, 16384, -16384, -32768]
        var wav: [UInt8] = []
        func text(_ value: String) { wav += Array(value.utf8) }
        func half(_ value: UInt16) { wav += [UInt8(value & 0xff), UInt8(value >> 8)] }
        func word(_ value: UInt32) { half(UInt16(value & 0xffff)); half(UInt16(value >> 16)) }
        text("RIFF"); word(44); text("WAVE")
        text("fmt "); word(16); half(1); half(2); word(8000); word(32000); half(4); half(16)
        text("data"); word(8)
        samples.forEach { half(UInt16(bitPattern: $0)) }

        var clip = NashiAudioClip()
        XCTAssertEqual(nashi_audio_decode(wav, wav.count, &clip), 0)
        XCTAssertEqual(clip.frames, 2)
        XCTAssertEqual(clip.channels, 2)
        XCTAssertEqual(clip.sample_rate, 8000)
        if let decoded = clip.samples, clip.frames == 2, clip.channels == 2 {
            XCTAssertEqual(Array(UnsafeBufferPointer(start: decoded, count: 4)), [0, 0.5, -0.5, -1])
        } else {
            XCTFail("no samples")
        }
        nashi_audio_clip_free(&clip)
        XCTAssertNil(clip.samples)
        XCTAssertEqual(clip.frames, 0)

        let other = [UInt8](repeating: 0x41, count: 64)
        XCTAssertLessThan(nashi_audio_decode(other, other.count, &clip), 0)
        XCTAssertNil(clip.samples)
        XCTAssertEqual(clip.frames, 0)
    }
}

final class MixerTests: XCTestCase {
    private func voice(_ samples: UnsafeMutablePointer<Float>, frames: UInt64, channels: UInt32 = 1) -> NashiAudioVoice {
        var voice = NashiAudioVoice()
        voice.clip = NashiAudioClip(samples: samples, frames: frames, channels: channels, sample_rate: 8)
        voice.volume = 1
        voice.target_volume = 1
        return voice
    }

    private func mix(_ voice: inout NashiAudioVoice, frames: Int, rate: UInt32 = 8) -> (more: Bool, out: [Float]) {
        var out = [Float](repeating: 0, count: 2 * frames)
        let more = out.withUnsafeMutableBufferPointer {
            nashi_audio_mix(&voice, $0.baseAddress, UInt64(frames), rate)
        }
        return (more != 0, out)
    }

    func testMixesVolumeAndPanAndAddsToWhatIsThere() {
        var samples: [Float] = [0.5, -0.5]
        samples.withUnsafeMutableBufferPointer {
            var one = voice($0.baseAddress!, frames: 2)
            one.volume = 0.5
            one.target_volume = 0.5
            one.pan = -0.5
            var out: [Float] = [1, 1, 0, 0, 0, 0]
            let more = out.withUnsafeMutableBufferPointer { nashi_audio_mix(&one, $0.baseAddress, 3, 8) }
            XCTAssertEqual(more, 0)
            XCTAssertEqual(out, [1.25, 1.125, -0.25, -0.125, 0, 0])
        }
    }

    func testHoldsVolumeAndPanToTheirRanges() {
        var samples: [Float] = [0.5, 0.25]
        samples.withUnsafeMutableBufferPointer {
            var loud = voice($0.baseAddress!, frames: 1, channels: 2)
            loud.volume = 3
            loud.target_volume = 3
            loud.pan = 2
            XCTAssertEqual(mix(&loud, frames: 1).out, [0, 0.25])
            var silent = voice($0.baseAddress!, frames: 1, channels: 2)
            silent.volume = .nan
            silent.target_volume = .nan
            XCTAssertEqual(mix(&silent, frames: 1).out, [0, 0])
            var centered = voice($0.baseAddress!, frames: 1, channels: 2)
            centered.pan = .nan
            XCTAssertEqual(mix(&centered, frames: 1).out, [0.5, 0.25])
        }
    }

    func testLoopsDelaysFadesAndResamples() {
        var samples: [Float] = [0.5, 0.25]
        samples.withUnsafeMutableBufferPointer {
            var looped = voice($0.baseAddress!, frames: 2)
            looped.passes_left = 1
            looped.delay = 0.125
            let heard = mix(&looped, frames: 6)
            XCTAssertFalse(heard.more)
            XCTAssertEqual(heard.out, [0, 0, 0.5, 0.5, 0.25, 0.25, 0.5, 0.5, 0.25, 0.25, 0, 0])

            var endless = voice($0.baseAddress!, frames: 2)
            endless.passes_left = -1
            XCTAssertTrue(mix(&endless, frames: 9).more)

            var fading = voice($0.baseAddress!, frames: 2)
            fading.target_volume = 0
            fading.fade = 0.25
            XCTAssertEqual(mix(&fading, frames: 2).out, [0.25, 0.25, 0, 0])

            // Twice the clip's rate: the frame between two samples lies halfway.
            var doubled = voice($0.baseAddress!, frames: 2)
            XCTAssertEqual(mix(&doubled, frames: 3, rate: 16).out, [0.5, 0.5, 0.375, 0.375, 0.25, 0.25])
        }
    }

    func testDevicePlaysAVoiceToItsEndOnTheSilentBackend() {
        let samples = UnsafeMutablePointer<Float>.allocate(capacity: 800)
        samples.initialize(repeating: 0, count: 800)
        defer { samples.deallocate() }
        XCTAssertEqual(nashi_audio_output_open(1), 0)
        var short = NashiAudioVoice()
        short.clip = NashiAudioClip(samples: samples, frames: 800, channels: 1, sample_rate: 8000)
        var endless = short
        endless.passes_left = -1
        nashi_audio_output_set(1, &short)
        nashi_audio_output_set(2, &endless)
        XCTAssertEqual(nashi_audio_output_is_playing(2), 1)
        for _ in 0..<500 where nashi_audio_output_is_playing(1) == 1 { Thread.sleep(forTimeInterval: 0.01) }
        XCTAssertEqual(nashi_audio_output_is_playing(1), 0)
        XCTAssertEqual(nashi_audio_output_is_playing(2), 1)
        nashi_audio_output_set(2, nil)
        XCTAssertEqual(nashi_audio_output_is_playing(2), 0)
    }
}
